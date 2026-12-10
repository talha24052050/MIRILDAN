import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  DatabaseService._();

  // v1: entries + earned_badges
  // v2: entries.play_count
  static const int schemaVersion = 2;

  static Database? _db;

  static Database get db {
    if (_db == null) {
      throw StateError('DatabaseService.init() henüz çağrılmadı.');
    }
    return _db!;
  }

  static Future<void> init() async {
    if (_db != null) return;
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'mirildan.db');
    _db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Testler için: bellek içi ya da verilen yoldaki veritabanını açar.
  static Future<void> initInMemory({String path = inMemoryDatabasePath}) async {
    if (_db != null) return;
    _db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        created_at INTEGER NOT NULL,
        type TEXT NOT NULL,
        color TEXT NOT NULL,
        audio_path TEXT,
        audio_duration_ms INTEGER,
        text TEXT,
        note TEXT,
        play_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE earned_badges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        badge_id TEXT NOT NULL UNIQUE,
        earned_at INTEGER NOT NULL
      )
    ''');
  }

  // Eski sürümden gelen kullanıcıların verisini koruyarak şemayı günceller.
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE entries ADD COLUMN play_count INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  static Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
