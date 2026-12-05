import 'package:equatable/equatable.dart';

/// Validated loan terms, ready for calculation.
class LoanRequest extends Equatable {
  const LoanRequest({
    required this.principal,
    required this.annualRatePercent,
    required this.tenureMonths,
  });

  final double principal;
  final double annualRatePercent;
  final int tenureMonths;

  @override
  List<Object?> get props => [principal, annualRatePercent, tenureMonths];
}
