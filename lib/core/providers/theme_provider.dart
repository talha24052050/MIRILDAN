import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import 'preferences_providers.dart';

const _themeKey = 'selected_theme';

class ThemeNotifier extends Notifier<AppThemeType> {
  @override
  AppThemeType build() {
    final prefs = ref.read(initialPreferencesProvider);
    if (prefs != null) return _parse(prefs.getString(_themeKey));
    _loadSaved();
    return AppThemeType.darkGalaxy;
  }

  static AppThemeType _parse(String? saved) =>
      AppThemeType.values.where((t) => t.name == saved).firstOrNull ??
      AppThemeType.darkGalaxy;

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themeKey);
    if (saved != null) state = _parse(saved);
  }

  Future<void> setTheme(AppThemeType type) async {
    state = type;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, type.name);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, AppThemeType>(
  ThemeNotifier.new,
);
