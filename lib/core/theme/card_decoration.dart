import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class CardDecoration {
  static final panel = BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.line),
    boxShadow: [
      BoxShadow(
        color: AppColors.navy.withValues(alpha: 0.04),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
