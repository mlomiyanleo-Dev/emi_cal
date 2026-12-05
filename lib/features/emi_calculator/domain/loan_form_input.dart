import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:equatable/equatable.dart';

/// Raw text entered in the loan form, exactly as the user sees it.
/// Parsing and validation happen in the domain layer, not in the widgets.
class LoanFormInput extends Equatable {
  const LoanFormInput({
    this.amountText = '',
    this.interestRateText = '',
    this.tenureText = '',
    this.tenureUnit = TenureUnit.years,
  });

  final String amountText;
  final String interestRateText;
  final String tenureText;
  final TenureUnit tenureUnit;

  String textOf(LoanField field) => switch (field) {
    LoanField.amount => amountText,
    LoanField.interestRate => interestRateText,
    LoanField.tenure => tenureText,
  };

  LoanFormInput withText(LoanField field, String text) => switch (field) {
    LoanField.amount => copyWith(amountText: text),
    LoanField.interestRate => copyWith(interestRateText: text),
    LoanField.tenure => copyWith(tenureText: text),
  };

  double? get amount => parseNumber(amountText);

  double? get interestRate => parseNumber(interestRateText);

  double? get tenureValue => parseNumber(tenureText);

  LoanFormInput copyWith({
    String? amountText,
    String? interestRateText,
    String? tenureText,
    TenureUnit? tenureUnit,
  }) {
    return LoanFormInput(
      amountText: amountText ?? this.amountText,
      interestRateText: interestRateText ?? this.interestRateText,
      tenureText: tenureText ?? this.tenureText,
      tenureUnit: tenureUnit ?? this.tenureUnit,
    );
  }

  @override
  List<Object?> get props => [
    amountText,
    interestRateText,
    tenureText,
    tenureUnit,
  ];
}
