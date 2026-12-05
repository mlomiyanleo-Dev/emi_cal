import 'dart:math';

import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_request.dart';

class LoanCalculationException implements Exception {
  const LoanCalculationException(this.message);

  final String message;

  @override
  String toString() => 'LoanCalculationException: $message';
}

/// Standard reducing-balance EMI formula:
/// EMI = P · r · (1 + r)^n / ((1 + r)^n − 1), with r = monthly rate.
class EmiCalculator {
  const EmiCalculator();

  EmiBreakdown calculate(LoanRequest request) {
    assert(request.principal > 0);
    assert(request.tenureMonths > 0);

    final months = request.tenureMonths;
    final monthlyRate = request.annualRatePercent / 1200;
    final double emi;
    if (monthlyRate == 0) {
      emi = request.principal / months;
    } else {
      final growth = pow(1 + monthlyRate, months).toDouble();
      emi = request.principal * monthlyRate * growth / (growth - 1);
    }

    if (!emi.isFinite || emi <= 0) {
      throw const LoanCalculationException(
        'These values are too large to calculate.',
      );
    }

    final totalPayment = monthlyRate == 0 ? request.principal : emi * months;
    if (!totalPayment.isFinite) {
      throw const LoanCalculationException(
        'These values are too large to calculate.',
      );
    }
    return EmiBreakdown(
      principal: request.principal,
      annualRatePercent: request.annualRatePercent,
      tenureMonths: months,
      monthlyEmi: emi,
      totalPayment: totalPayment,
      totalInterest: max(0, totalPayment - request.principal),
    );
  }
}
