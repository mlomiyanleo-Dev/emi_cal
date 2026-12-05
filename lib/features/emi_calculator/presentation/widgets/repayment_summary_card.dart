import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/core/theme/card_decoration.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/emi_breakdown_legend.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/emi_donut_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:emi_cal/core/localization/app_strings.dart';

class RepaymentSummaryCard extends StatelessWidget {
  const RepaymentSummaryCard({super.key, required this.breakdown});

  final EmiBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final principalShare = breakdown.principalShare;
    final interestShare = breakdown.interestShare;

    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: CardDecoration.panel,
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  context.strings.t('summary.title'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.segmentTrack,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.strings.t('summary.based_on_rate', {
                      'rate': formatInputNumber(breakdown.annualRatePercent),
                    }),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MonthlyEmiBanner(monthlyEmi: breakdown.monthlyEmi),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: context.strings.t('summary.total_principal'),
                    value: formatRupees(breakdown.principal),
                    percent: '${principalShare.toStringAsFixed(1)}%',
                    dotColor: AppColors.navy,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: context.strings.t('summary.total_interest'),
                    value: formatRupees(breakdown.totalInterest),
                    percent: '${interestShare.toStringAsFixed(1)}%',
                    dotColor: AppColors.interest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _TotalPaymentRow(total: breakdown.totalPayment),
            const SizedBox(height: 14),
            Text(
              context.strings.t('summary.chart_title'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 12,
              children: [
                EmiDonutChart(breakdown: breakdown),
                EmiBreakdownLegend(breakdown: breakdown),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyEmiBanner extends StatelessWidget {
  const _MonthlyEmiBanner({required this.monthlyEmi});

  final double monthlyEmi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatRupees(monthlyEmi, fractionDigits: 2),
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: AppColors.card,
                        ),
                      ),
                    ),
                    Text(
                      context.strings.t('summary.monthly_emi_label'),
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.8,
                        color: AppColors.line,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  context.strings.t('summary.monthly_emi_caption'),
                  style: const TextStyle(fontSize: 11, color: AppColors.line),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.card.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.credit_card,
              size: 16,
              color: AppColors.card,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.percent,
    required this.dotColor,
  });

  final String label;
  final String value;
  final String percent;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.page,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 4,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                percent,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalPaymentRow extends StatelessWidget {
  const _TotalPaymentRow({required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.page,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.line),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            context.strings.t('summary.total_payment_row'),
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          Text(
            formatRupees(total),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
