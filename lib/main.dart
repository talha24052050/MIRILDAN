import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers/preferences_providers.dart';
import 'data/services/database_service.dart';
import 'features/settings/data/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.init();
  await NotificationService.instance.init();
  // Tema ve dil ilk karede doğru gelsin diye tercihler önceden yüklenir.
  final prefs = await SharedPreferences.getInstance();
  // Firebase config dosyaları (google-services.json / GoogleService-Info.plist)
  // FlutterFire CLI ile eklenene kadar hata fırlatmaz; misafir mod çalışmaya devam eder.
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(
    ProviderScope(
      overrides: [initialPreferencesProvider.overrideWithValue(prefs)],
      child: const MiriildanApp(),
    ),
  );
}
