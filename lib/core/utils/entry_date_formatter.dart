import 'package:intl/intl.dart';

import '../localization/l10n/app_localizations.dart';

/// Kullanıcının seçtiği tarih gösterim biçimi (PRD: kesin / göreceli / ay bazlı).
enum DateDisplay { exact, relative, month }

class EntryDateFormatter {
  EntryDateFormatter._();

  static const int _minutesPerHour = 60;
  static const int _hoursPerDay = 24;
  static const int _relativeDayLimit = 7;

  static String format(
    DateTime date, {
    required DateDisplay mode,
    required AppLocalizations l10n,
    required String locale,
    DateTime? now,
  }) {
    switch (mode) {
      case DateDisplay.exact:
        return DateFormat('d MMMM yyyy, HH:mm', locale).format(date);
      case DateDisplay.month:
        return DateFormat('MMMM yyyy', locale).format(date);
      case DateDisplay.relative:
        return _relative(date, l10n, locale, now ?? DateTime.now());
    }
  }

  static String _relative(
    DateTime date,
    AppLocalizations l10n,
    String locale,
    DateTime now,
  ) {
    final diff = now.difference(date);
    if (diff.isNegative || diff.inMinutes < 1) return l10n.dateJustNow;
    if (diff.inMinutes < _minutesPerHour) {
      return l10n.dateMinutesAgo(diff.inMinutes);
    }
    if (diff.inHours < _hoursPerDay) return l10n.dateHoursAgo(diff.inHours);

    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final days = today.difference(day).inDays;
    if (days == 1) return l10n.listViewYesterday;
    if (days < _relativeDayLimit) return l10n.dateDaysAgo(days);
    return DateFormat('d MMMM yyyy', locale).format(date);
  }
}
