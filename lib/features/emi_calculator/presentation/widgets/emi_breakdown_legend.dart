import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:material_ui/material_ui.dart';
import 'package:emi_cal/core/localization/app_strings.dart';

class EmiBreakdownLegend extends StatelessWidget {
  const EmiBreakdownLegend({super.key, required this.breakdown});

  final EmiBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 124, maxWidth: 220),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LegendItem(
            label: strings.t('summary.legend_principal'),
            amount: breakdown.principal,
            percent: breakdown.principalShare,
            color: AppColors.navy,
          ),
          _LegendItem(
            label: strings.t('summary.legend_interest'),
            amount: breakdown.totalInterest,
            percent: breakdown.interestShare,
            color: AppColors.interest,
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.amount,
    required this.percent,
    required this.color,
  });

  final String label;
  final double amount;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  formatRupees(amount),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${percent.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
