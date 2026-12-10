import 'dart:async';
import 'dart:math';

import 'package:just_audio/just_audio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers/entries_providers.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/entry_filter.dart';
import '../../../data/repositories/entry_repository.dart';
import '../data/audio_player_service.dart';

part 'list_view_providers.g.dart';

// Filtre durumu — renk ve tip seçimi
@riverpod
class EntryListFilter extends _$EntryListFilter {
  @override
  EntryFilter build() => const EntryFilter();

  void setColor(EntryColor? color) => state = state.withColor(color);

  void setType(EntryType? type) => state = state.withType(type);

  void setPeriod(EntryPeriod period) => state = state.withPeriod(period);

  void clear() => state = const EntryFilter();
}

// Filtreli kayıt listesi
@riverpod
Future<List<Entry>> filteredEntries(Ref ref) {
  ref.watch(entriesRevisionProvider);
  final filter = ref.watch(entryListFilterProvider);
  return EntryRepository().getAll(
    color: filter.color,
    type: filter.type,
    from: filter.periodStart(DateTime.now()),
  );
}

// Ses oynatıcı servisi — uygulama boyunca tekil
@Riverpod(keepAlive: true)
AudioPlayerService audioPlayerService(Ref ref) {
  final service = JustAudioPlayerService();
  ref.onDispose(service.dispose);
  return service;
}

// Oynatıcı kontrolcüsü — hangi kaydın çaldığını ve durumu yönetir
// Durum: çalan kaydın id'si (null = hiçbir şey çalmıyor)
@Riverpod(keepAlive: true)
class PlayerNotifier extends _$PlayerNotifier {
  StreamSubscription<ProcessingState>? _completionSub;

  // Karışık dinlemede sıradaki kayıtlar (PRD: shuffle oynatma)
  final List<Entry> _queue = [];

  @override
  int? build() {
    ref.onDispose(() => _completionSub?.cancel());
    return null;
  }

  bool get isShuffling => _queue.isNotEmpty;

  Future<void> toggle(Entry entry) async {
    if (entry.audioPath == null) return;
    final service = ref.read(audioPlayerServiceProvider);

    if (state == entry.id) {
      // Aynı kayıt — duraklat/devam et
      if (service.isPlaying) {
        await service.pause();
      } else {
        await service.play();
      }
      return;
    }

    // Elle başka bir kayıt seçildi — karışık sıra biter
    _queue.clear();
    await _start(entry);
  }

  /// Ses içeren kayıtları rastgele sırayla art arda çalar.
  /// Çalınacak kayıt yoksa false döner.
  Future<bool> shuffle(List<Entry> entries, {Random? random}) async {
    final playable = entries.where((e) => e.audioPath != null).toList()
      ..shuffle(random);
    if (playable.isEmpty) return false;
    _queue
      ..clear()
      ..addAll(playable.skip(1));
    await _start(playable.first);
    return true;
  }

  Future<void> _start(Entry entry) async {
    final service = ref.read(audioPlayerServiceProvider);
    _completionSub?.cancel();
    await service.stop();
    state = entry.id;
    await service.load(entry.audioPath!);
    await service.play();
    await _countPlay(entry.id);

    // Kayıt bitince sıradakine geç ya da sıfırla
    _completionSub = service.processingStateStream.listen((ps) {
      if (ps != ProcessingState.completed || state != entry.id) return;
      if (_queue.isNotEmpty) {
        _start(_queue.removeAt(0));
      } else {
        service.seekToStart();
        state = null;
      }
    });
  }

  // Dinlenme sayısını artırır (PRD 3.4). Sayım başarısız olsa da çalma sürer.
  Future<void> _countPlay(int id) async {
    try {
      await EntryRepository().incrementPlayCount(id);
      ref.read(entriesRevisionProvider.notifier).bump();
    } catch (_) {}
  }

  Future<void> stop() async {
    _queue.clear();
    _completionSub?.cancel();
    _completionSub = null;
    await ref.read(audioPlayerServiceProvider).stop();
    state = null;
  }
}
