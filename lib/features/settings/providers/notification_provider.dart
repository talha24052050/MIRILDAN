import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../data/notification_service.dart';

class NotificationNotifier extends Notifier<({bool enabled, TimeOfDay time})> {
  static const _defaultTime = TimeOfDay(hour: 20, minute: 0);

  @override
  ({bool enabled, TimeOfDay time}) build() {
    _loadSaved();
    return (enabled: false, time: _defaultTime);
  }

  Future<void> _loadSaved() async {
    final prefs = await PreferencesRepository().get();
    TimeOfDay time = _defaultTime;
    if (prefs.notificationTime != null) {
      final parts = prefs.notificationTime!.split(':');
      if (parts.length == 2) {
        time = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 20,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    }
    state = (enabled: prefs.notificationsEnabled, time: time);
  }

  Future<void> setEnabled(bool enabled) async {
    state = (enabled: enabled, time: state.time);
    final repo = PreferencesRepository();
    final current = await repo.get();
    await repo.save(current.copyWith(notificationsEnabled: enabled));

    if (enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) {
        // İzin verilmediyse anahtarı geri kapat; kullanıcıyı zorlamayız.
        state = (enabled: false, time: state.time);
        await repo.save(current.copyWith(notificationsEnabled: false));
        return;
      }
      await _schedule(state.time);
    } else {
      await NotificationService.instance.cancelAll();
    }
  }

  Future<void> setTime(TimeOfDay time) async {
    state = (enabled: state.enabled, time: time);
    final timeStr =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
    final repo = PreferencesRepository();
    final current = await repo.get();
    await repo.save(current.copyWith(notificationTime: timeStr));

    if (state.enabled) await _schedule(time);
  }

  /// Dil değişince bildirimi yeni dildeki metinle yeniden kurar.
  Future<void> refreshLanguage() async {
    if (state.enabled) await _schedule(state.time);
  }

  Future<void> _schedule(TimeOfDay time) {
    final l10n = lookupAppLocalizations(ref.read(localeProvider));
    return NotificationService.instance.scheduleDailyReminder(
      time,
      title: l10n.appName,
      body: l10n.notifReminderBody,
      channelName: l10n.notifChannelName,
      channelDescription: l10n.notifChannelDescription,
    );
  }
}

final notificationProvider =
    NotifierProvider<NotificationNotifier, ({bool enabled, TimeOfDay time})>(
      NotificationNotifier.new,
    );
