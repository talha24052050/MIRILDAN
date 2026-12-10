import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/emotion_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/providers/date_display_provider.dart';
import '../../../../core/providers/entries_providers.dart';
import '../../../../core/utils/entry_date_formatter.dart';
import '../../../../core/utils/duration_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../data/models/entry.dart';
import '../../../../data/repositories/entry_repository.dart';
import '../../../../data/services/audio_file_service.dart';
import '../../../list_view/providers/list_view_providers.dart';
import '../../../sharing/data/sharing_service.dart';
import '../../../../core/theme/app_palette.dart';

class EntryDetailSheet extends ConsumerStatefulWidget {
  const EntryDetailSheet({super.key, required this.entry, this.onDeleted});

  final Entry entry;
  final VoidCallback? onDeleted;

  static Future<void> show(
    BuildContext context,
    Entry entry, {
    VoidCallback? onDeleted,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: isTablet(context)
          ? const BoxConstraints(maxWidth: 560)
          : null,
      builder: (_) => EntryDetailSheet(entry: entry, onDeleted: onDeleted),
    );
  }

  @override
  ConsumerState<EntryDetailSheet> createState() => _EntryDetailSheetState();
}

class _EntryDetailSheetState extends ConsumerState<EntryDetailSheet> {
  bool _sharing = false;
  bool _pickingColor = false;

  // Renk ve dinlenme sayısı sayfa açıkken değişebildiği için yerel kopya
  late Entry entry = widget.entry;
  VoidCallback? get onDeleted => widget.onDeleted;

  bool get _hasAudio =>
      entry.audioPath != null &&
      (entry.type == EntryType.audio || entry.type == EntryType.mixed);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final emotionColor = EmotionColor.values.byName(entry.color.name);
    final dateStr = EntryDateFormatter.format(
      entry.createdAt,
      mode: ref.watch(dateDisplayProvider),
      l10n: l10n,
      locale: context.localeTag,
    );
    final playingId = ref.watch(playerProvider);
    final isPlaying = playingId == entry.id;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: context.palette.surface.withValues(alpha: 0.88),
            border: Border(
              top: BorderSide(color: context.palette.hairline, width: 0.5),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.palette.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Renk + tarih
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: emotionColor.color,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      emotionColor.label(context.l10n),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: emotionColor.color,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      dateStr,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: context.palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Renk değiştirme (PRD: kayıt rengini sonradan değiştirme)
                if (_pickingColor) ...[
                  _ColorChooser(selected: emotionColor, onSelect: _changeColor),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // İçerik
                if (_hasAudio)
                  _AudioRow(
                    entry: entry,
                    isPlaying: isPlaying,
                    onToggle: _togglePlay,
                  ),

                if (entry.text != null && entry.text!.isNotEmpty) ...[
                  if (entry.type == EntryType.mixed)
                    const SizedBox(height: AppSpacing.md),
                  Text(
                    entry.text!,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: context.palette.onSurface,
                    ),
                  ),
                ],

                if (entry.note != null && entry.note!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    entry.note!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: context.palette.onSurfaceVariant,
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),

                // Renk + Paylaş + Sil butonları
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () =>
                            setState(() => _pickingColor = !_pickingColor),
                        icon: const Icon(Icons.palette_outlined, size: 18),
                        label: Text(l10n.changeColor),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _sharing
                            ? null
                            : () => _handleShare(context),
                        icon: _sharing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.share_outlined, size: 18),
                        label: Text(context.l10n.share),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () => _handleDelete(context),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                        child: Text(context.l10n.listViewDeleteTitle),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _togglePlay() async {
    final wasCurrent = ref.read(playerProvider) == entry.id;
    await ref.read(playerProvider.notifier).toggle(entry);
    // Yeni bir dinleme başladıysa sayacı ekranda da artır
    if (!wasCurrent && mounted) {
      setState(() => entry = entry.copyWith(playCount: entry.playCount + 1));
    }
  }

  Future<void> _changeColor(EmotionColor color) async {
    final newColor = EntryColor.values.byName(color.name);
    setState(() {
      entry = entry.copyWith(color: newColor);
      _pickingColor = false;
    });
    await EntryRepository().updateColor(entry.id, newColor);
    ref.read(entriesRevisionProvider.notifier).bump();
  }

  Future<void> _handleShare(BuildContext context) async {
    setState(() => _sharing = true);
    try {
      await SharingService.instance.shareEntry(context: context, entry: entry);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _handleDelete(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.listViewDeleteTitle,
      body: l10n.listViewDeleteBody,
      cancelLabel: l10n.listViewDeleteCancel,
      confirmLabel: l10n.listViewDeleteConfirm,
    );
    if (!confirmed) return;

    if (ref.read(playerProvider) == entry.id) {
      await ref.read(playerProvider.notifier).stop();
    }
    if (entry.audioPath != null) {
      await AudioFileService.delete(entry.audioPath!);
    }
    await EntryRepository().delete(entry.id);
    ref.read(entriesRevisionProvider.notifier).bump();

    if (context.mounted) {
      Navigator.of(context).pop();
      onDeleted?.call();
    }
  }
}

class _AudioRow extends StatelessWidget {
  const _AudioRow({
    required this.entry,
    required this.isPlaying,
    required this.onToggle,
  });

  final Entry entry;
  final bool isPlaying;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final duration = entry.audioDurationMs != null
        ? DurationFormatter.format(
            Duration(milliseconds: entry.audioDurationMs!),
          )
        : '--:--';

    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: isPlaying ? l10n.detailPause : l10n.detailPlay,
          onPressed: onToggle,
          icon: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          duration,
          style: AppTextStyles.labelSmall.copyWith(
            color: context.palette.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(
          l10n.detailPlayCount(entry.playCount),
          style: AppTextStyles.labelSmall.copyWith(
            color: context.palette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ColorChooser extends StatelessWidget {
  const _ColorChooser({required this.selected, required this.onSelect});

  final EmotionColor selected;
  final ValueChanged<EmotionColor> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: EmotionColor.values.map((c) {
        final isSelected = c == selected;
        return Semantics(
          label: c.label(l10n),
          selected: isSelected,
          button: true,
          child: GestureDetector(
            onTap: () => onSelect(c),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.color,
                border: isSelected
                    ? Border.all(color: context.palette.onSurface, width: 2)
                    : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
