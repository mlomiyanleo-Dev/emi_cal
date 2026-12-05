import 'package:equatable/equatable.dart';

/// Result of an EMI calculation.
class EmiBreakdown extends Equatable {
  const EmiBreakdown({
    required this.principal,
    required this.annualRatePercent,
    required this.tenureMonths,
    required this.monthlyEmi,
    required this.totalPayment,
    required this.totalInterest,
  });

  final double principal;
  final double annualRatePercent;
  final int tenureMonths;
  final double monthlyEmi;
  final double totalPayment;
  final double totalInterest;

  double get principalShare =>
      (principal / totalPayment * 100).clamp(0, 100).toDouble();

  double get interestShare => 100 - principalShare;

  @override
  List<Object?> get props => [
    principal,
    annualRatePercent,
    tenureMonths,
    monthlyEmi,
    totalPayment,
    totalInterest,
  ];
}
