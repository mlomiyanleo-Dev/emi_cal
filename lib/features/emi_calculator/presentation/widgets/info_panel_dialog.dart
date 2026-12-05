import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:emi_cal/features/emi_calculator/presentation/info_panel.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/amortization_table.dart';
import 'package:material_ui/material_ui.dart';

class InfoPanelDialog extends StatelessWidget {
  const InfoPanelDialog({
    super.key,
    required this.panel,
    required this.breakdown,
  });

  final InfoPanel panel;
  final EmiBreakdown? breakdown;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 512),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.strings.t(panel.titleKey),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _content(context),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.line),
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.strings.t('actions.close')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final bodyKey = panel.bodyKey;
    if (bodyKey != null) {
      return Text(
        context.strings.t(bodyKey),
        style: const TextStyle(fontSize: 14, color: AppColors.muted),
      );
    }
    final result = breakdown;
    if (result == null) {
      return Text(
        context.strings.t('amortization.placeholder'),
        style: TextStyle(fontSize: 14, color: AppColors.muted),
      );
    }
    return AmortizationTable(breakdown: result);
  }
}
