import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mirildan/core/localization/l10n/app_localizations.dart';
import 'package:mirildan/core/localization/l10n_extensions.dart';
import 'package:mirildan/core/utils/entry_date_formatter.dart';
import 'package:mirildan/data/models/entry_filter.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    await initializeDateFormatting('en');
  });

  final tr = lookupAppLocalizations(const Locale('tr'));
  final now = DateTime(2025, 6, 15, 12, 0);

  String fmt(DateTime d, DateDisplay mode, {String locale = 'tr'}) =>
      EntryDateFormatter.format(
        d,
        mode: mode,
        l10n: locale == 'tr' ? tr : lookupAppLocalizations(Locale(locale)),
        locale: locale,
        now: now,
      );

  group('EntryDateFormatter', () {
    test('kesin gösterim tarih ve saati verir', () {
      expect(
        fmt(DateTime(2025, 6, 1, 9, 5), DateDisplay.exact),
        '1 Haziran 2025, 09:05',
      );
    });

    test('ay bazlı gösterim yalnızca ay ve yılı verir', () {
      expect(fmt(DateTime(2025, 6, 1), DateDisplay.month), 'Haziran 2025');
    });

    test('göreceli gösterim', () {
      expect(fmt(now, DateDisplay.relative), tr.dateJustNow);
      expect(
        fmt(now.subtract(const Duration(hours: 3)), DateDisplay.relative),
        tr.dateHoursAgo(3),
      );
      expect(
        fmt(DateTime(2025, 6, 14, 8), DateDisplay.relative),
        tr.listViewYesterday,
      );
      expect(
        fmt(DateTime(2025, 6, 10, 12), DateDisplay.relative),
        tr.dateDaysAgo(5),
      );
    });
  });

  group('localeUpperCase', () {
    test('Türkçede i → İ', () {
      expect(localeUpperCase('bugün iyi', 'tr'), 'BUGÜN İYİ');
      expect(localeUpperCase('bugün iyi', 'en'), 'BUGÜN IYI');
    });
  });

  group('EntryFilter.periodStart', () {
    // 15 Haziran 2025 bir pazar
    test('bugün, bu hafta (pazartesi), bu ay', () {
      const f = EntryFilter();
      expect(f.periodStart(now), isNull);
      expect(
        f.withPeriod(EntryPeriod.today).periodStart(now),
        DateTime(2025, 6, 15),
      );
      expect(
        f.withPeriod(EntryPeriod.week).periodStart(now),
        DateTime(2025, 6, 9),
      );
      expect(
        f.withPeriod(EntryPeriod.month).periodStart(now),
        DateTime(2025, 6, 1),
      );
    });
  });
}
