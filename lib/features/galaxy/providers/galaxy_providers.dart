import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers/entries_providers.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/entry_filter.dart';
import '../../../data/repositories/entry_repository.dart';

part 'galaxy_providers.g.dart';

// Galaksi filtre durumu — renk ve tip seçimi
@riverpod
class GalaxyFilter extends _$GalaxyFilter {
  @override
  EntryFilter build() => const EntryFilter();

  void setColor(EntryColor? color) => state = state.withColor(color);

  void setType(EntryType? type) => state = state.withType(type);

  void setPeriod(EntryPeriod period) => state = state.withPeriod(period);

  void clear() => state = const EntryFilter();
}

// Filtreli tüm kayıtlar — galaksi canvas'ı için
@riverpod
Future<List<Entry>> galaxyEntries(Ref ref) {
  ref.watch(entriesRevisionProvider);
  final filter = ref.watch(galaxyFilterProvider);
  return EntryRepository().getAll(
    color: filter.color,
    type: filter.type,
    from: filter.periodStart(DateTime.now()),
  );
}
