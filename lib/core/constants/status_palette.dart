import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/constants/app_colors.dart';

/// A status color with its tinted background.
class StatusTone {
  const StatusTone(this.color, this.lightBackground);

  final Color color;
  final Color lightBackground;

  /// Tinted background: a fixed light tint, or the color at low alpha in dark mode.
  Color background(bool isDark) =>
      isDark ? color.withValues(alpha: 0.15) : lightBackground;
}

/// Colors for appointment and order statuses, in one place.
class StatusPalette {
  static const pending = StatusTone(Color(0xFFE87E41), Color(0xFFFFF3EB));
  static const confirmed = StatusTone(AppColors.kInfo, Color(0xFFE0EFFF));
  static const completed = StatusTone(Color(0xFF34C759), Color(0xFFE0FBE8));
  static const cancelled = StatusTone(
    AppColors.kContentWarning,
    AppColors.kDangerTint,
  );
}

/// The blue "info" look used for upcoming appointments.
class InfoTone {
  static Color icon(bool isDark) =>
      isDark ? AppColors.kInfoLight : AppColors.kInfo;

  static Color iconBackground(bool isDark) => isDark
      ? AppColors.kInfoBase.withValues(alpha: 0.2)
      : AppColors.kStatusInfoBackground;

  static Color cardBackground(bool isDark) => isDark
      ? AppColors.kInfoBase.withValues(alpha: 0.1)
      : AppColors.kInfoTint;
}
