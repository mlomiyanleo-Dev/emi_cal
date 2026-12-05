import 'package:equatable/equatable.dart';

class LoanPreset extends Equatable {
  const LoanPreset({
    required this.labelKey,
    required this.principal,
    required this.annualRatePercent,
    required this.tenureYears,
  });

  /// Translation key for the preset name, e.g. `presets.home`.
  final String labelKey;
  final double principal;
  final double annualRatePercent;
  final int tenureYears;

  @override
  List<Object?> get props => [
    labelKey,
    principal,
    annualRatePercent,
    tenureYears,
  ];
}
