import 'package:flutter/foundation.dart';

import 'entry.dart';

/// Zaman filtresi (PRD: bugün / bu hafta / bu ay).
enum EntryPeriod { all, today, week, month }

/// Liste ve galaksi ekranlarının ortak filtre durumu.
@immutable
class EntryFilter {
  const EntryFilter({this.color, this.type, this.period = EntryPeriod.all});

  final EntryColor? color;
  final EntryType? type;
  final EntryPeriod period;

  bool get isActive =>
      color != null || type != null || period != EntryPeriod.all;

  EntryFilter withColor(EntryColor? value) =>
      EntryFilter(color: value, type: type, period: period);

  EntryFilter withType(EntryType? value) =>
      EntryFilter(color: color, type: value, period: period);

  EntryFilter withPeriod(EntryPeriod value) =>
      EntryFilter(color: color, type: type, period: value);

  /// Seçili dönemin başlangıcı; hafta pazartesi başlar.
  DateTime? periodStart(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (period) {
      EntryPeriod.all => null,
      EntryPeriod.today => today,
      EntryPeriod.week => today.subtract(
        Duration(days: now.weekday - DateTime.monday),
      ),
      EntryPeriod.month => DateTime(now.year, now.month),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is EntryFilter &&
      other.color == color &&
      other.type == type &&
      other.period == period;

  @override
  int get hashCode => Object.hash(color, type, period);
}
