import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_palette.dart';

class DateGroupHeader extends StatelessWidget {
  const DateGroupHeader({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xs,
      ),
      child: Text(
        _label(context, date),
        style: AppTextStyles.labelSmall.copyWith(
          color: context.palette.onSurfaceVariant,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  String _label(BuildContext context, DateTime date) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);

    final tag = context.localeTag;
    if (d == today) return localeUpperCase(l10n.listViewToday, tag);
    if (d == yesterday) return localeUpperCase(l10n.listViewYesterday, tag);
    return localeUpperCase(DateFormat('d MMMM yyyy', tag).format(date), tag);
  }
}
