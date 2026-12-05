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
                panel.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _content(),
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
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    final body = panel.body;
    if (body != null) {
      return Text(
        body,
        style: const TextStyle(fontSize: 14, color: AppColors.muted),
      );
    }
    final result = breakdown;
    if (result == null) {
      return const Text(
        'Calculate your EMI to see the monthly repayment schedule.',
        style: TextStyle(fontSize: 14, color: AppColors.muted),
      );
    }
    return AmortizationTable(breakdown: result);
  }
}
