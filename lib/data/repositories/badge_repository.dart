import 'package:sqflite/sqflite.dart';

import '../models/earned_badge.dart';
import '../services/database_service.dart';

class BadgeRepository {
  Database get _db => DatabaseService.db;

  Future<List<EarnedBadge>> getAll() async {
    final rows = await _db.query('earned_badges', orderBy: 'earned_at ASC');
    return rows
        .map(
          (row) => EarnedBadge(
            id: row['id'] as int,
            badgeId: row['badge_id'] as String,
            earnedAt: DateTime.fromMillisecondsSinceEpoch(
              row['earned_at'] as int,
            ),
          ),
        )
        .toList();
  }

  Future<Set<String>> earnedIds() async {
    final rows = await _db.query('earned_badges', columns: ['badge_id']);
    return rows.map((r) => r['badge_id'] as String).toSet();
  }

  /// Rozeti kazanılmış olarak kaydeder. Daha önce kazanılmışsa `false` döner.
  Future<bool> award(String badgeId, {DateTime? at}) async {
    final existing = await _db.query(
      'earned_badges',
      where: 'badge_id = ?',
      whereArgs: [badgeId],
      limit: 1,
    );
    if (existing.isNotEmpty) return false;
    await _db.insert('earned_badges', {
      'badge_id': badgeId,
      'earned_at': (at ?? DateTime.now()).millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    return true;
  }

  Future<void> deleteAll() async {
    await _db.delete('earned_badges');
  }
}
