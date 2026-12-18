import 'package:flutter/material.dart';

import '../../data/models/entry.dart';
import '../../data/models/entry_filter.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';
import '../constants/emotion_colors.dart';
import '../localization/l10n_extensions.dart';
import '../theme/app_palette.dart';

/// Zaman, renk ve tür filtresini tek yerden seçtiren alt sayfa.
/// Galaksi ekranında kullanılır; seçimler anında [onChanged] ile iletilir.
class EntryFilterSheet extends StatefulWidget {
  const EntryFilterSheet({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final EntryFilter initial;
  final ValueChanged<EntryFilter> onChanged;

  static Future<void> show(
    BuildContext context, {
    required EntryFilter initial,
    required ValueChanged<EntryFilter> onChanged,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.surface,
      builder: (_) => EntryFilterSheet(initial: initial, onChanged: onChanged),
    );
  }

  @override
  State<EntryFilterSheet> createState() => _EntryFilterSheetState();
}

class _EntryFilterSheetState extends State<EntryFilterSheet> {
  late EntryFilter _filter = widget.initial;

  void _update(EntryFilter next) {
    setState(() => _filter = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.filterTitle,
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: context.palette.onSurface,
                  ),
                ),
                const Spacer(),
                if (_filter.isActive)
                  TextButton(
                    onPressed: () => _update(const EntryFilter()),
                    child: Text(l10n.filterClear),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PeriodChips(
              selected: _filter.period,
              onSelected: (p) => _update(_filter.withPeriod(p)),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: EmotionColor.values.map((e) {
                final color = EntryColor.values.byName(e.name);
                final selected = _filter.color == color;
                return Semantics(
                  label: e.label(l10n),
                  selected: selected,
                  button: true,
                  child: GestureDetector(
                    onTap: () =>
                        _update(_filter.withColor(selected ? null : color)),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: e.color,
                        border: selected
                            ? Border.all(
                                color: context.palette.onSurface,
                                width: 2,
                              )
                            : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final (type, label) in [
                  (EntryType.audio, l10n.listViewFilterAudio),
                  (EntryType.text, l10n.listViewFilterText),
                  (EntryType.mixed, l10n.listViewFilterMixed),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _filter.type == type,
                    onSelected: (on) =>
                        _update(_filter.withType(on ? type : null)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bugün / bu hafta / bu ay seçimi; seçili olana tekrar dokunmak kaldırır.
class PeriodChips extends StatelessWidget {
  const PeriodChips({
    super.key,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  final EntryPeriod selected;
  final ValueChanged<EntryPeriod> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = [
      (EntryPeriod.today, l10n.periodToday),
      (EntryPeriod.week, l10n.periodWeek),
      (EntryPeriod.month, l10n.periodMonth),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final (period, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: selected == period,
            selectedColor: AppColors.accent.withValues(alpha: 0.25),
            visualDensity: compact ? VisualDensity.compact : null,
            onSelected: (on) => onSelected(on ? period : EntryPeriod.all),
          ),
      ],
    );
  }
}
