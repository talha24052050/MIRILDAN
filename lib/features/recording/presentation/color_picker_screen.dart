import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/emotion_colors.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/providers/entries_providers.dart';
import '../../../data/models/entry.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/services/audio_file_service.dart';
import '../../../data/services/badge_service.dart';
import '../../../core/theme/app_palette.dart';

class ColorPickerScreen extends ConsumerStatefulWidget {
  const ColorPickerScreen({
    super.key,
    this.audioPath,
    this.audioDurationMs,
    this.text,
  }) : assert(
         audioPath != null || text != null,
         'audioPath veya text sağlanmalı',
       );

  final String? audioPath;
  final int? audioDurationMs;
  final String? text;

  @override
  ConsumerState<ColorPickerScreen> createState() => _ColorPickerScreenState();
}

class _ColorPickerScreenState extends ConsumerState<ColorPickerScreen> {
  EmotionColor? _selected;
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selected == null || _saving) return;
    setState(() => _saving = true);

    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final snackBg = context.palette.surface;

    try {
      final entryColor = EntryColor.values.byName(_selected!.name);
      final extra = _noteController.text.trim();
      final hasAudio = widget.audioPath != null;

      // Ses kaydına eklenen birkaç kelime kaydı "karışık" yapar (PRD 3.1);
      // yazılı kayıtta ise alan not olarak saklanır.
      final entry = Entry(
        id: 0,
        createdAt: DateTime.now(),
        type: _resolveType(extra),
        color: entryColor,
        audioPath: widget.audioPath,
        audioDurationMs: widget.audioDurationMs,
        text: hasAudio ? (extra.isEmpty ? widget.text : extra) : widget.text,
        note: hasAudio || extra.isEmpty ? null : extra,
      );

      final saved = await EntryRepository().insert(entry);
      ref.read(entriesRevisionProvider.notifier).bump();
      final earned = await _evaluateBadges(saved);

      if (!mounted) return;
      router.go(AppRoutes.galaxy);
      for (final badge in earned) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.badgeEarned(badge.title(l10n))),
            backgroundColor: snackBg,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.recordSaveError),
          backgroundColor: context.palette.surface,
        ),
      );
    }
  }

  Future<void> _cancel() async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.recordCancelConfirmTitle,
      body: l10n.recordCancelConfirmBodyColorPicker,
      cancelLabel: l10n.recordCancelConfirmNo,
      confirmLabel: l10n.recordCancelConfirmYes,
    );
    if (!mounted || !confirmed) return;

    if (widget.audioPath != null) {
      await AudioFileService.delete(widget.audioPath!);
    }
    if (!mounted) return;
    final router = GoRouter.of(context);
    if (router.canPop()) router.pop();
  }

  // Rozet hesabı kaydı engellememeli; hata olursa sessizce geçilir.
  Future<List<BadgeId>> _evaluateBadges(Entry saved) async {
    try {
      return await BadgeService.evaluateAfterInsert(saved);
    } catch (_) {
      return const [];
    }
  }

  EntryType _resolveType(String extra) {
    final hasWords = widget.text != null || extra.isNotEmpty;
    if (widget.audioPath != null && hasWords) return EntryType.mixed;
    if (widget.audioPath != null) return EntryType.audio;
    return EntryType.text;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!_saving) await _cancel();
      },
      child: Scaffold(
        backgroundColor: context.palette.background,
        appBar: AppBar(
          backgroundColor: context.palette.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: context.palette.onSurface),
            onPressed: _saving ? null : _cancel,
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet(context) ? 480 : double.infinity,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.recordColorTitle,
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: context.palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _ColorGrid(
                    selected: _selected,
                    onSelect: (c) {
                      HapticFeedback.selectionClick();
                      setState(() => _selected = c);
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    widget.audioPath != null
                        ? context.l10n.recordMixedHint
                        : context.l10n.recordAddNote,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: context.palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _noteController,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: context.palette.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: context.l10n.recordNoteHint,
                      hintStyle: AppTextStyles.bodyLarge.copyWith(
                        color: context.palette.onSurfaceVariant,
                      ),
                      filled: true,
                      fillColor: context.palette.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(AppSpacing.md),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_selected != null && !_saving) ? _save : null,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(context.l10n.recordSave),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _saving ? null : _cancel,
                      child: Text(
                        context.l10n.recordCancel,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: context.palette.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorGrid extends StatelessWidget {
  const _ColorGrid({required this.selected, required this.onSelect});

  final EmotionColor? selected;
  final ValueChanged<EmotionColor> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 0.85,
      children: EmotionColor.values.map((e) {
        final isSelected = selected == e;
        return GestureDetector(
          onTap: () => onSelect(e),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: Duration(milliseconds: AppDuration.fast),
                width: isSelected
                    ? AppSize.colorSwatchSizeSelected
                    : AppSize.colorSwatchSize,
                height: isSelected
                    ? AppSize.colorSwatchSizeSelected
                    : AppSize.colorSwatchSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: e.color,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: e.color.withValues(alpha: 0.6),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                  border: isSelected
                      ? Border.all(color: context.palette.onSurface, width: 2)
                      : null,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                e.label(context.l10n),
                style: AppTextStyles.labelSmall.copyWith(
                  color: isSelected
                      ? context.palette.onSurface
                      : context.palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
