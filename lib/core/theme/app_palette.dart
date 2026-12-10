import 'package:flutter/material.dart';

/// Seçili temaya göre ekran renkleri.
///
/// Ekranlar sabit `AppColors.dark*` yerine bunu kullanır; böylece Beyaz
/// Minimal veya Kağıt teması seçildiğinde tüm ekranlar da değişir.
class AppPalette {
  const AppPalette._({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.divider,
    required this.isDark,
  });

  factory AppPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppPalette._(
      background: theme.scaffoldBackgroundColor,
      surface: scheme.surface,
      surfaceVariant: scheme.surfaceContainerHighest,
      onSurface: scheme.onSurface,
      onSurfaceVariant: scheme.onSurfaceVariant,
      divider: scheme.outline,
      isDark: theme.brightness == Brightness.dark,
    );
  }

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color divider;
  final bool isDark;

  /// Cam (glass) efektli yüzeylerde ince kenarlık rengi.
  Color get hairline => onSurface.withValues(alpha: isDark ? 0.08 : 0.12);
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => AppPalette.of(this);
}
