import 'package:flutter/widgets.dart';

import '../../data/services/badge_service.dart';
import '../constants/emotion_colors.dart';
import 'l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// intl için geçerli dil etiketi (örn. "tr", "en").
  String get localeTag => Localizations.localeOf(this).toLanguageTag();
}

/// Duygu renginin seçili dildeki adı.
extension EmotionColorL10n on EmotionColor {
  String label(AppLocalizations l10n) {
    switch (this) {
      case EmotionColor.yellow:
        return l10n.emotionYellow;
      case EmotionColor.blue:
        return l10n.emotionBlue;
      case EmotionColor.red:
        return l10n.emotionRed;
      case EmotionColor.green:
        return l10n.emotionGreen;
      case EmotionColor.purple:
        return l10n.emotionPurple;
      case EmotionColor.gray:
        return l10n.emotionGray;
      case EmotionColor.pink:
        return l10n.emotionPink;
      case EmotionColor.orange:
        return l10n.emotionOrange;
    }
  }
}

/// Dile duyarlı büyük harf: Dart'ın toUpperCase'i Türkçe "i"yi "I" yapar,
/// doğrusu "İ" olmalı (örn. "Ekim" → "EKİM").
String localeUpperCase(String text, String localeTag) {
  if (localeTag.startsWith('tr')) {
    return text.replaceAll('i', 'İ').toUpperCase();
  }
  return text.toUpperCase();
}

/// Rozetin seçili dildeki adı ve açıklaması.
extension BadgeIdL10n on BadgeId {
  String title(AppLocalizations l10n) => switch (this) {
    BadgeId.firstWhisper => l10n.badgeFirstWhisperTitle,
    BadgeId.tenMoments => l10n.badgeTenMomentsTitle,
    BadgeId.fiftyMoments => l10n.badgeFiftyMomentsTitle,
    BadgeId.rainbow => l10n.badgeRainbowTitle,
    BadgeId.nightOwl => l10n.badgeNightOwlTitle,
    BadgeId.earlyBird => l10n.badgeEarlyBirdTitle,
    BadgeId.welcomeBack => l10n.badgeWelcomeBackTitle,
    BadgeId.bothWays => l10n.badgeBothWaysTitle,
  };

  String description(AppLocalizations l10n) => switch (this) {
    BadgeId.firstWhisper => l10n.badgeFirstWhisperDesc,
    BadgeId.tenMoments => l10n.badgeTenMomentsDesc,
    BadgeId.fiftyMoments => l10n.badgeFiftyMomentsDesc,
    BadgeId.rainbow => l10n.badgeRainbowDesc,
    BadgeId.nightOwl => l10n.badgeNightOwlDesc,
    BadgeId.earlyBird => l10n.badgeEarlyBirdDesc,
    BadgeId.welcomeBack => l10n.badgeWelcomeBackDesc,
    BadgeId.bothWays => l10n.badgeBothWaysDesc,
  };
}
