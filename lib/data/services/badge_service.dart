import '../models/entry.dart';
import '../repositories/badge_repository.dart';
import '../repositories/entry_repository.dart';

/// Gizli rozetler (PRD Faz 11). Kullanıcıya önceden gösterilmez;
/// kayıt yaptıkça kendiliğinden ortaya çıkar.
enum BadgeId {
  firstWhisper,
  tenMoments,
  fiftyMoments,
  rainbow,
  nightOwl,
  earlyBird,
  welcomeBack,
  bothWays,
}

class BadgeService {
  const BadgeService._();

  static const int tenMomentsThreshold = 10;
  static const int fiftyMomentsThreshold = 50;
  static const int nightOwlEndHour = 5; // 00:00–04:59
  static const int earlyBirdStartHour = 5; // 05:00–07:59
  static const int earlyBirdEndHour = 8;
  static const Duration welcomeBackGap = Duration(days: 14);

  /// Yeni kayıt sonrası koşulu sağlanan rozetler (saf fonksiyon, test edilebilir).
  static Set<BadgeId> qualifying({
    required Entry entry,
    required int totalEntries,
    required int distinctColors,
    DateTime? previousEntryAt,
  }) {
    final hour = entry.createdAt.hour;
    return {
      if (totalEntries >= 1) BadgeId.firstWhisper,
      if (totalEntries >= tenMomentsThreshold) BadgeId.tenMoments,
      if (totalEntries >= fiftyMomentsThreshold) BadgeId.fiftyMoments,
      if (distinctColors >= EntryColor.values.length) BadgeId.rainbow,
      if (hour < nightOwlEndHour) BadgeId.nightOwl,
      if (hour >= earlyBirdStartHour && hour < earlyBirdEndHour)
        BadgeId.earlyBird,
      if (previousEntryAt != null &&
          entry.createdAt.difference(previousEntryAt) >= welcomeBackGap)
        BadgeId.welcomeBack,
      if (entry.type == EntryType.mixed) BadgeId.bothWays,
    };
  }

  /// Kayıt eklendikten sonra çağrılır; yeni kazanılan rozetleri döner.
  static Future<List<BadgeId>> evaluateAfterInsert(
    Entry entry, {
    EntryRepository? entries,
    BadgeRepository? badges,
  }) async {
    final entryRepo = entries ?? EntryRepository();
    final badgeRepo = badges ?? BadgeRepository();

    final candidates = qualifying(
      entry: entry,
      totalEntries: await entryRepo.count(),
      distinctColors: (await entryRepo.countByColor()).length,
      previousEntryAt: await entryRepo.latestBefore(entry.createdAt),
    );

    final newlyEarned = <BadgeId>[];
    for (final id in BadgeId.values.where(candidates.contains)) {
      if (await badgeRepo.award(id.name, at: entry.createdAt)) {
        newlyEarned.add(id);
      }
    }
    return newlyEarned;
  }
}
