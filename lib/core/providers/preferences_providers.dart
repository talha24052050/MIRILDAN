import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulama açılışında `main` içinde yüklenen SharedPreferences.
///
/// Override edildiğinde tema, dil ve tarih tercihi ilk karede doğru gelir
/// (eski sürümde önce varsayılan tema görünüp sonra değişiyordu).
/// Testlerde override edilmezse `null` döner ve notifier'lar
/// tercihleri arka planda yükler.
final initialPreferencesProvider = Provider<SharedPreferences?>((_) => null);

/// Cihazın dili — ilk açılışta TR/EN seçimi için (PRD 3.1).
final deviceLocaleProvider = Provider<Locale>(
  (_) => PlatformDispatcher.instance.locale,
);
