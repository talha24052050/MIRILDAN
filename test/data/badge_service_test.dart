import 'package:flutter_test/flutter_test.dart';
import 'package:mirildan/data/models/entry.dart';
import 'package:mirildan/data/repositories/entry_repository.dart';
import 'package:mirildan/data/services/badge_service.dart';
import 'package:mirildan/data/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Entry _entry(DateTime at, {EntryType type = EntryType.text}) =>
    Entry(id: 1, createdAt: at, type: type, color: EntryColor.blue, text: 'x');

void main() {
  group('BadgeService.qualifying', () {
    test('ilk kayıt yalnızca İlk Fısıltı verir (öğlen)', () {
      final result = BadgeService.qualifying(
        entry: _entry(DateTime(2025, 5, 5, 13)),
        totalEntries: 1,
        distinctColors: 1,
      );
      expect(result, {BadgeId.firstWhisper});
    });

    test('gece, sabah ve karışık kayıt rozetleri', () {
      expect(
        BadgeService.qualifying(
          entry: _entry(DateTime(2025, 5, 5, 2)),
          totalEntries: 2,
          distinctColors: 1,
        ),
        contains(BadgeId.nightOwl),
      );
      expect(
        BadgeService.qualifying(
          entry: _entry(DateTime(2025, 5, 5, 6, 30)),
          totalEntries: 2,
          distinctColors: 1,
        ),
        contains(BadgeId.earlyBird),
      );
      expect(
        BadgeService.qualifying(
          entry: _entry(DateTime(2025, 5, 5, 12), type: EntryType.mixed),
          totalEntries: 2,
          distinctColors: 1,
        ),
        contains(BadgeId.bothWays),
      );
    });

    test('sayı, gökkuşağı ve uzun aradan dönüş', () {
      final result = BadgeService.qualifying(
        entry: _entry(DateTime(2025, 5, 30, 12)),
        totalEntries: 50,
        distinctColors: EntryColor.values.length,
        previousEntryAt: DateTime(2025, 5, 1, 12),
      );
      expect(
        result,
        containsAll([
          BadgeId.tenMoments,
          BadgeId.fiftyMoments,
          BadgeId.rainbow,
          BadgeId.welcomeBack,
        ]),
      );
    });

    test('13 günlük ara Tekrar Merhaba vermez', () {
      final result = BadgeService.qualifying(
        entry: _entry(DateTime(2025, 5, 14, 12)),
        totalEntries: 2,
        distinctColors: 1,
        previousEntryAt: DateTime(2025, 5, 1, 12),
      );
      expect(result, isNot(contains(BadgeId.welcomeBack)));
    });
  });

  group('BadgeService.evaluateAfterInsert', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });
    setUp(() => DatabaseService.initInMemory());
    tearDown(DatabaseService.close);

    test('rozet bir kez kazanılır', () async {
      final repo = EntryRepository();
      final saved = await repo.insert(_entry(DateTime(2025, 5, 5, 13)));
      expect(await BadgeService.evaluateAfterInsert(saved), [
        BadgeId.firstWhisper,
      ]);
      final second = await repo.insert(_entry(DateTime(2025, 5, 5, 14)));
      expect(await BadgeService.evaluateAfterInsert(second), isEmpty);
    });
  });
}
