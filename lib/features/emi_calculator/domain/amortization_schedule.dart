import 'dart:math';

import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:equatable/equatable.dart';

class AmortizationRow extends Equatable {
  const AmortizationRow({
    required this.month,
    required this.principalPaid,
    required this.interestPaid,
    required this.closingBalance,
  });

  final int month;
  final double principalPaid;
  final double interestPaid;
  final double closingBalance;

  @override
  List<Object?> get props => [
    month,
    principalPaid,
    interestPaid,
    closingBalance,
  ];
}

/// Month-by-month repayment schedule, capped at [limit] rows.
List<AmortizationRow> buildAmortizationSchedule(
  EmiBreakdown breakdown, {
  required int limit,
}) {
  final monthlyRate = breakdown.annualRatePercent / 1200;
  final rowCount = min(breakdown.tenureMonths, limit);
  var balance = breakdown.principal;
  final rows = <AmortizationRow>[];

  for (var month = 1; month <= rowCount; month++) {
    final interest = balance * monthlyRate;
    final isFinalMonth = month == breakdown.tenureMonths;
    final principalPart = isFinalMonth
        ? balance
        : breakdown.monthlyEmi - interest;
    final closingBalance = isFinalMonth ? 0.0 : balance - principalPart;
    rows.add(
      AmortizationRow(
        month: month,
        principalPaid: principalPart,
        interestPaid: interest,
        closingBalance: closingBalance,
      ),
    );
    balance = closingBalance;
  }
  return rows;
}
