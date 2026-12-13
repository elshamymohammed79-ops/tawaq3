import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

class AppToastTheme {
  static const surface = AppColors.background;
  static const surfaceRaised = AppColors.surfaceRaised;
  static const border = AppColors.border;
  static const text = AppColors.textPrimary;
  static const mutedText = AppColors.textSecondary;

  static const success = AppColors.accent;
  static const error = Color(0xFFE86C70);
  static const warning = Color(0xFFE8B85C);
  static const info = AppColors.away;

  static const radius = 14.0;
  static const maxWidth = 420.0;

  static const titleStyle = TextStyle(
    fontFamily: 'Inter',
    color: text,
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );

  static const messageStyle = TextStyle(
    fontFamily: 'Inter',
    color: mutedText,
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w400,
  );
}
