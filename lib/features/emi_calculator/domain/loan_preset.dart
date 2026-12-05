import 'package:equatable/equatable.dart';

class LoanPreset extends Equatable {
  const LoanPreset({
    required this.label,
    required this.principal,
    required this.annualRatePercent,
    required this.tenureYears,
  });

  final String label;
  final double principal;
  final double annualRatePercent;
  final int tenureYears;

  @override
  List<Object?> get props => [label, principal, annualRatePercent, tenureYears];
}
