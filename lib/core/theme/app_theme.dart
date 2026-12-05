import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTheme {
  /// Hindi uses Noto Sans Devanagari, which has the glyphs for Devanagari
  /// script; other languages use Inter.
  static ThemeData light({String languageCode = 'en'}) {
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
    final textTheme = languageCode == 'hi'
        ? GoogleFonts.notoSansDevanagariTextTheme(base.textTheme)
        : GoogleFonts.interTextTheme(base.textTheme);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.page,
      textTheme: textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
    );
  }
}
