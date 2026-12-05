import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.light(
      primary: AppColors.teal,
      onPrimary: AppColors.card,
      secondary: AppColors.navy,
      onSecondary: AppColors.card,
      surface: AppColors.card,
      onSurface: AppColors.ink,
      error: AppColors.error,
      onError: AppColors.card,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.page,
      textTheme: GoogleFonts.interTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    );
  }
}
