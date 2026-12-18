import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/repositories/badge_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/services/audio_file_service.dart';
import 'notification_service.dart';

/// "Tüm Verileri Sil": kayıtlar, ses dosyaları, rozetler, tercihler ve
/// zamanlanmış bildirimler cihazdan kaldırılır.
class DataResetService {
  const DataResetService._();

  static Future<void> deleteEverything({
    EntryRepository? entries,
    BadgeRepository? badges,
  }) async {
    await (entries ?? EntryRepository()).deleteAll();
    await (badges ?? BadgeRepository()).deleteAll();
    await AudioFileService.deleteAll();
    try {
      await NotificationService.instance.cancelAll();
    } catch (_) {
      // Bildirim eklentisi hazır değilse silme işlemi yine de tamamlanır.
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
