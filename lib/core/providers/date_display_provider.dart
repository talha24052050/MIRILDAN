import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/entry_date_formatter.dart';
import 'preferences_providers.dart';

const _dateDisplayKey = 'date_display';

class DateDisplayNotifier extends Notifier<DateDisplay> {
  @override
  DateDisplay build() {
    final prefs = ref.read(initialPreferencesProvider);
    if (prefs != null) return _parse(prefs.getString(_dateDisplayKey));
    _loadSaved();
    return DateDisplay.exact;
  }

  static DateDisplay _parse(String? saved) =>
      DateDisplay.values.where((d) => d.name == saved).firstOrNull ??
      DateDisplay.exact;

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_dateDisplayKey);
    if (saved != null) state = _parse(saved);
  }

  Future<void> setDisplay(DateDisplay display) async {
    state = display;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateDisplayKey, display.name);
  }
}

final dateDisplayProvider = NotifierProvider<DateDisplayNotifier, DateDisplay>(
  DateDisplayNotifier.new,
);
