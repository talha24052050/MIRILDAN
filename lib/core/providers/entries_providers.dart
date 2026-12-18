import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Kayıtlar değiştiğinde (ekleme, silme, renk, dinlenme) artan sayaç.
/// Kayıt okuyan tüm provider'lar bunu izler; böylece liste, galaksi ve
/// ayarlar ekranı tek bir `bump()` çağrısıyla birlikte yenilenir.
class EntriesRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final entriesRevisionProvider = NotifierProvider<EntriesRevision, int>(
  EntriesRevision.new,
);

/// Silinmekte olan kayıtların id'leri.
/// Dismissible kaydırıldığı anda öğenin ağaçtan çıkması gerekir; veritabanı
/// silmesi bitene kadar öğe bu küme sayesinde listeden senkron olarak gizlenir.
class HiddenEntryIds extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  void hide(int id) => state = {...state, id};

  void reveal(int id) => state = {...state}..remove(id);
}

final hiddenEntryIdsProvider = NotifierProvider<HiddenEntryIds, Set<int>>(
  HiddenEntryIds.new,
);
