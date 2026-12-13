import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTextStyles {
  const AppTextStyles._();

  static const display = TextStyle(
    fontFamily: 'Barlow Condensed',
    fontSize: 36,
    fontWeight: FontWeight.w800,
    fontStyle: FontStyle.italic,
    height: 1,
    color: AppColors.textPrimary,
  );

  static const eyebrow = TextStyle(
    fontFamily: 'Barlow Condensed',
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: 2.24,
    color: AppColors.accent,
  );

  static const sectionTitle = TextStyle(
    fontFamily: 'Barlow Condensed',
    fontSize: 20,
    fontWeight: FontWeight.w800,
    fontStyle: FontStyle.italic,
    height: 1,
    color: AppColors.textPrimary,
  );

  static const body = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1,
    color: AppColors.textSecondary,
  );

  static const bodyStrong = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.textPrimary,
  );
}
