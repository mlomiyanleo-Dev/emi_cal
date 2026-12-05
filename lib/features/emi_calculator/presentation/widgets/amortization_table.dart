import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/domain/amortization_schedule.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:material_ui/material_ui.dart';
import 'package:emi_cal/core/localization/app_strings.dart';

class AmortizationTable extends StatelessWidget {
  const AmortizationTable({super.key, required this.breakdown});

  static const int maxRows = 360;

  final EmiBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final rows = buildAmortizationSchedule(breakdown, limit: maxRows);
    final isTruncated = breakdown.tenureMonths > maxRows;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _TableRow(
          cells: [
            strings.t('amortization.month'),
            strings.t('amortization.principal'),
            strings.t('amortization.interest'),
            strings.t('amortization.balance'),
          ],
          isHeader: true,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              return _TableRow(
                cells: [
                  '${row.month}',
                  formatRupees(row.principalPaid),
                  formatRupees(row.interestPaid),
                  formatRupees(row.closingBalance),
                ],
              );
            },
          ),
        ),
        if (isTruncated)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              strings.t('amortization.truncated', {'months': '$maxRows'}),
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
      ],
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.cells, this.isHeader = false});

  final List<String> cells;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 12,
      fontWeight: isHeader ? FontWeight.w600 : FontWeight.w400,
      color: AppColors.ink,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isHeader ? AppColors.fieldBorder : AppColors.line,
          ),
        ),
      ),
      child: Row(
        children: [
          for (var index = 0; index < cells.length; index++)
            Expanded(
              flex: index == 0 ? 1 : 2,
              child: Text(
                cells[index],
                textAlign: index == 0 ? TextAlign.left : TextAlign.right,
                style: style,
              ),
            ),
        ],
      ),
    );
  }
}
