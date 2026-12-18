import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'preferences_providers.dart';

const _localeKey = 'selected_locale';
const _supportedCodes = ['tr', 'en'];

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final prefs = ref.read(initialPreferencesProvider);
    final saved = prefs?.getString(_localeKey);
    if (saved != null && _supportedCodes.contains(saved)) return Locale(saved);
    if (prefs == null) _loadSaved();
    return _fromDevice();
  }

  // Kayıtlı tercih yoksa cihaz diline göre seç: Türkçe cihazda TR, diğerlerinde EN.
  Locale _fromDevice() {
    final device = ref.read(deviceLocaleProvider).languageCode;
    return Locale(device == 'tr' ? 'tr' : 'en');
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    if (code != null &&
        _supportedCodes.contains(code) &&
        code != state.languageCode) {
      state = Locale(code);
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  Future<void> setLanguageCode(String code) => setLocale(Locale(code));
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
