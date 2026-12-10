import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/entries_providers.dart';
import '../../../data/models/entry.dart';
import '../../../data/repositories/badge_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/services/badge_service.dart';

/// Minimal istatistik: toplam kayıt ve renk dağılımı.
typedef EntryStats = ({int total, Map<EntryColor, int> byColor});

final entryStatsProvider = FutureProvider<EntryStats>((ref) async {
  ref.watch(entriesRevisionProvider);
  final byColor = await EntryRepository().countByColor();
  final total = byColor.values.fold<int>(0, (sum, c) => sum + c);
  return (total: total, byColor: byColor);
});

/// Kazanılmış rozetler, kazanılma sırasıyla.
final earnedBadgesProvider = FutureProvider<List<BadgeId>>((ref) async {
  ref.watch(entriesRevisionProvider);
  final earned = await BadgeRepository().getAll();
  return earned
      .map(
        (b) => BadgeId.values.where((id) => id.name == b.badgeId).firstOrNull,
      )
      .whereType<BadgeId>()
      .toList();
});
