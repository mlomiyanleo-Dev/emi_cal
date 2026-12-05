import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';

extension LoanFieldPresentation on LoanField {
  String label(TenureUnit unit) => switch (this) {
    LoanField.amount => 'Loan Amount (₹)',
    LoanField.interestRate => 'Annual Interest Rate (%)',
    LoanField.tenure =>
      unit == TenureUnit.years ? 'Loan Tenure (years)' : 'Loan Tenure (months)',
  };

  String get placeholder => switch (this) {
    LoanField.amount => 'e.g. 10,00,000',
    LoanField.interestRate => 'e.g. 9',
    LoanField.tenure => 'e.g. 5',
  };

  String? get prefixText => this == LoanField.amount ? '₹' : null;

  String? get suffixText => this == LoanField.interestRate ? '%' : null;
}

/// Range, tick labels and text mapping for a field's slider.
class LoanSliderSpec {
  const LoanSliderSpec({
    required this.min,
    required this.max,
    required this.step,
    required this.marks,
    required this.toText,
    this.hint,
  });

  factory LoanSliderSpec.forField(LoanField field, TenureUnit unit) {
    return switch (field) {
      LoanField.amount => LoanSliderSpec(
        min: 500000,
        max: 10000000,
        step: 50000,
        marks: const ['5L', '20L', '50L', '1Cr'],
        hint: 'Min ₹50,000 - Max ₹10 Cr',
        toText: (value) => groupIntegerDigits(value.round().toString()),
      ),
      LoanField.interestRate => LoanSliderSpec(
        min: 5,
        max: 20,
        step: 0.1,
        marks: const ['5%', '20%'],
        hint: 'Current market average: 8.5% - 11.5%',
        toText: (value) => formatInputNumber((value * 10).round() / 10),
      ),
      LoanField.tenure => LoanSliderSpec(
        min: 1,
        max: unit == TenureUnit.years ? 30 : 360,
        step: 1,
        marks: ['1', unit == TenureUnit.years ? '30 years' : '360 months'],
        toText: (value) => value.round().toString(),
      ),
    };
  }

  final double min;
  final double max;
  final double step;
  final List<String> marks;
  final String Function(double value) toText;
  final String? hint;

  int get divisions => ((max - min) / step).round();

  double clamp(double value) => value.clamp(min, max).toDouble();
}
