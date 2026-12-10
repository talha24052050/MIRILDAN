import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mirildan/data/models/entry.dart';
import 'package:mirildan/data/repositories/badge_repository.dart';
import 'package:mirildan/data/repositories/entry_repository.dart';
import 'package:mirildan/data/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Entry _entry({
  DateTime? at,
  EntryColor color = EntryColor.blue,
  EntryType type = EntryType.text,
}) => Entry(
  id: 0,
  createdAt: at ?? DateTime(2025, 3, 10, 12),
  type: type,
  color: color,
  text: 'not',
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('EntryRepository ek işlemler', () {
    late EntryRepository repo;

    setUp(() async {
      await DatabaseService.initInMemory();
      repo = EntryRepository();
    });
    tearDown(DatabaseService.close);

    test('updateColor yalnızca rengi değiştirir', () async {
      final saved = await repo.insert(_entry());
      await repo.updateColor(saved.id, EntryColor.red);
      final read = await repo.getById(saved.id);
      expect(read!.color, EntryColor.red);
      expect(read.text, 'not');
    });

    test('incrementPlayCount sayacı artırır', () async {
      final saved = await repo.insert(_entry());
      expect(saved.playCount, 0);
      await repo.incrementPlayCount(saved.id);
      await repo.incrementPlayCount(saved.id);
      expect((await repo.getById(saved.id))!.playCount, 2);
    });

    test('countByColor ve deleteAll', () async {
      await repo.insert(_entry(color: EntryColor.blue));
      await repo.insert(_entry(color: EntryColor.blue));
      await repo.insert(_entry(color: EntryColor.green));
      expect(await repo.countByColor(), {
        EntryColor.blue: 2,
        EntryColor.green: 1,
      });

      await repo.deleteAll();
      expect(await repo.count(), 0);
      expect(await repo.countByColor(), isEmpty);
    });

    test('latestBefore önceki en yeni kaydı bulur', () async {
      await repo.insert(_entry(at: DateTime(2025, 1, 1)));
      await repo.insert(_entry(at: DateTime(2025, 2, 1)));
      expect(await repo.latestBefore(DateTime(2025, 3, 1)), DateTime(2025, 2));
      expect(await repo.latestBefore(DateTime(2024, 12, 1)), isNull);
    });

    test('getAll from ile tarihe göre süzer', () async {
      await repo.insert(_entry(at: DateTime(2025, 1, 1)));
      await repo.insert(_entry(at: DateTime(2025, 2, 1)));
      final recent = await repo.getAll(from: DateTime(2025, 1, 15));
      expect(recent.length, 1);
    });
  });

  group('BadgeRepository', () {
    setUp(() => DatabaseService.initInMemory());
    tearDown(DatabaseService.close);

    test('aynı rozet iki kez verilmez', () async {
      final repo = BadgeRepository();
      expect(await repo.award('firstWhisper'), isTrue);
      expect(await repo.award('firstWhisper'), isFalse);
      expect(await repo.earnedIds(), {'firstWhisper'});
      await repo.deleteAll();
      expect(await repo.earnedIds(), isEmpty);
    });
  });

  group('Şema geçişi', () {
    test('v1 veritabanı v2ye veri kaybetmeden yükselir', () async {
      final dir = await Directory.systemTemp.createTemp('mirildan_db');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/v1.db';

      // Faz 3'teki v1 şeması (play_count yok)
      final v1 = await openDatabase(
        path,
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE entries (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              created_at INTEGER NOT NULL,
              type TEXT NOT NULL,
              color TEXT NOT NULL,
              audio_path TEXT,
              audio_duration_ms INTEGER,
              text TEXT,
              note TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE earned_badges (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              badge_id TEXT NOT NULL UNIQUE,
              earned_at INTEGER NOT NULL
            )
          ''');
        },
      );
      await v1.insert('entries', {
        'created_at': DateTime(2025, 1, 1).millisecondsSinceEpoch,
        'type': 'text',
        'color': 'pink',
        'text': 'eski kayıt',
      });
      await v1.close();

      await DatabaseService.initInMemory(path: path);
      addTearDown(DatabaseService.close);

      final all = await EntryRepository().getAll();
      expect(all.single.text, 'eski kayıt');
      expect(all.single.playCount, 0);
    });
  });
}
