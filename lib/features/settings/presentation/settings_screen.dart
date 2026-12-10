import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/constants/emotion_colors.dart';
import '../../../core/providers/date_display_provider.dart';
import '../../../core/providers/entries_providers.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/entry_date_formatter.dart';
import '../../../data/models/entry.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/services/badge_service.dart';
import '../../list_view/providers/list_view_providers.dart';
import '../data/data_export_service.dart';
import '../data/data_reset_service.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/notification_provider.dart';
import '../providers/settings_data_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final themeType = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);
    final notif = ref.watch(notificationProvider);
    final authUser = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          _SectionHeader(l10n.settingsAppearanceSection),
          _ThemeTile(current: themeType),
          _LanguageTile(current: locale.languageCode),
          const _DateDisplayTile(),
          _SectionHeader(l10n.settingsNotificationsSection),
          SwitchListTile(
            title: Text(l10n.settingsNotifications),
            value: notif.enabled,
            onChanged: (v) =>
                ref.read(notificationProvider.notifier).setEnabled(v),
          ),
          if (notif.enabled)
            ListTile(
              title: Text(l10n.settingsNotificationTime),
              trailing: Text(
                notif.time.format(context),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              onTap: () => _pickTime(context, ref, notif.time),
            ),
          _SectionHeader(l10n.settingsAccountSection),
          authUser.when(
            data: (user) => user != null
                ? Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: Text(
                          user.email ??
                              user.displayName ??
                              l10n.settingsAccount,
                        ),
                        subtitle: Text(user.email != null ? '' : user.uid),
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout),
                        title: Text(l10n.settingsSignOut),
                        onTap: () => _confirmSignOut(context, ref),
                      ),
                    ],
                  )
                : ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(l10n.settingsGuest),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => context.push('/auth'),
                  ),
            loading: () => ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(l10n.settingsGuest),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => context.push('/auth'),
            ),
            error: (_, e) => ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(l10n.settingsGuest),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => context.push('/auth'),
            ),
          ),
          _SectionHeader(l10n.settingsStatsSection),
          const _StatsTile(),
          _SectionHeader(l10n.settingsBadgesSection),
          const _BadgesTile(),
          _SectionHeader(l10n.settingsDataSection),
          ListTile(
            leading: const Icon(Icons.ios_share_outlined),
            title: Text(l10n.settingsExport),
            subtitle: Text(l10n.settingsExportSubtitle),
            onTap: () => _export(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.settingsDeleteAll),
            textColor: Theme.of(context).colorScheme.error,
            iconColor: Theme.of(context).colorScheme.error,
            onTap: () => _confirmDeleteAll(context, ref),
          ),
          _SectionHeader(l10n.settingsAboutSection),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Mırıldan'),
            trailing: const Text('v1.0.0'),
          ),
          SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    TimeOfDay current,
  ) async {
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) {
      await ref.read(notificationProvider.notifier).setTime(picked);
    }
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsSignOutConfirmTitle),
        content: Text(l10n.settingsSignOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.settingsSignOut),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).signOut();
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsDeleteAllConfirmTitle),
        content: Text(l10n.settingsDeleteAllConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final doneText = l10n.settingsDeleteAllDone;
    final router = GoRouter.of(context);

    await ref.read(playerProvider.notifier).stop();
    await DataResetService.deleteEverything();

    // Bellekteki tercihleri ve kayıt listelerini sıfırla
    ref.invalidate(themeProvider);
    ref.invalidate(localeProvider);
    ref.invalidate(dateDisplayProvider);
    ref.invalidate(notificationProvider);
    ref.invalidate(onboardingCompletedProvider);
    ref.read(entriesRevisionProvider.notifier).bump();

    router.go('/onboarding');
    messenger.showSnackBar(SnackBar(content: Text(doneText)));
  }

  Future<void> _export(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final emptyText = context.l10n.settingsExportEmpty;
    final entries = await EntryRepository().getAll();
    if (entries.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(emptyText)));
      return;
    }
    await DataExportService.shareAsFile(entries);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _ThemeTile extends ConsumerWidget {
  const _ThemeTile({required this.current});
  final AppThemeType current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final labels = {
      AppThemeType.darkGalaxy: l10n.settingsThemeDarkGalaxy,
      AppThemeType.gradientNight: l10n.settingsThemeGradientNight,
      AppThemeType.whiteMinimal: l10n.settingsThemeWhiteMinimal,
      AppThemeType.paper: l10n.settingsThemePaper,
    };

    return ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: Text(l10n.settingsTheme),
      trailing: Text(
        labels[current] ?? current.name,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      onTap: () => _showPicker(context, ref, labels),
    );
  }

  void _showPicker(
    BuildContext context,
    WidgetRef ref,
    Map<AppThemeType, String> labels,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: RadioGroup<AppThemeType>(
          groupValue: current,
          onChanged: (v) {
            if (v != null) {
              ref.read(themeProvider.notifier).setTheme(v);
              Navigator.pop(ctx);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: AppThemeType.values
                .map(
                  (t) => RadioListTile<AppThemeType>(
                    title: Text(labels[t] ?? t.name),
                    value: t,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends ConsumerWidget {
  const _LanguageTile({required this.current});
  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ListTile(
      leading: const Icon(Icons.language),
      title: Text(l10n.settingsLanguage),
      trailing: Text(
        current == 'tr' ? l10n.settingsLanguageTr : l10n.settingsLanguageEn,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      onTap: () => _showPicker(
        context,
        ref,
        trLabel: l10n.settingsLanguageTr,
        enLabel: l10n.settingsLanguageEn,
      ),
    );
  }

  void _showPicker(
    BuildContext context,
    WidgetRef ref, {
    required String trLabel,
    required String enLabel,
  }) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: RadioGroup<String>(
          groupValue: current,
          onChanged: (v) {
            if (v != null) {
              ref.read(localeProvider.notifier).setLanguageCode(v).then((_) {
                ref.read(notificationProvider.notifier).refreshLanguage();
              });
              Navigator.pop(ctx);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(title: Text(trLabel), value: 'tr'),
              RadioListTile<String>(title: Text(enLabel), value: 'en'),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateDisplayTile extends ConsumerWidget {
  const _DateDisplayTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(dateDisplayProvider);
    final labels = {
      DateDisplay.exact: l10n.dateFormatExact,
      DateDisplay.relative: l10n.dateFormatRelative,
      DateDisplay.month: l10n.dateFormatMonthOnly,
    };
    return ListTile(
      leading: const Icon(Icons.event_outlined),
      title: Text(l10n.settingsDateFormat),
      trailing: Text(
        labels[current]!,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        builder: (ctx) => SafeArea(
          child: RadioGroup<DateDisplay>(
            groupValue: current,
            onChanged: (v) {
              if (v != null) {
                ref.read(dateDisplayProvider.notifier).setDisplay(v);
                Navigator.pop(ctx);
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: DateDisplay.values
                  .map(
                    (d) => RadioListTile<DateDisplay>(
                      title: Text(labels[d]!),
                      value: d,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsTile extends ConsumerWidget {
  const _StatsTile();

  // Renk dağılımı çubuğunun yüksekliği
  static const double _barHeight = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(entryStatsProvider).value;
    if (stats == null) return const SizedBox.shrink();

    final ordered = EmotionColor.values
        .map((e) => (e, stats.byColor[EntryColor.values.byName(e.name)] ?? 0))
        .where((p) => p.$2 > 0)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsStatsTotal(stats.total),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (stats.total > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(_barHeight / 2),
              child: SizedBox(
                height: _barHeight,
                child: Row(
                  children: [
                    for (final (color, count) in ordered)
                      Expanded(
                        flex: count,
                        child: Container(color: color.color),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                for (final (color, count) in ordered)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.color,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${color.label(l10n)} $count',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BadgesTile extends ConsumerWidget {
  const _BadgesTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final earned = ref.watch(earnedBadgesProvider).value ?? const [];
    final hidden = BadgeId.values.length - earned.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final badge in earned)
          ListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: Text(badge.title(l10n)),
            subtitle: Text(badge.description(l10n)),
          ),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: Text(
            earned.isEmpty
                ? l10n.badgesNoneYet
                : l10n.badgesHiddenCount(hidden),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
