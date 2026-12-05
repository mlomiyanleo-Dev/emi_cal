import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_request.dart';

class LoanValidation {
  const LoanValidation({required this.errors, this.request});

  /// Error message per invalid field. Empty when the input is valid.
  final Map<LoanField, String> errors;

  /// Calculation input, present only when [errors] is empty.
  final LoanRequest? request;
}

class LoanInputValidator {
  const LoanInputValidator();

  static const _monthTolerance = 1e-3;

  String? errorFor(LoanField field, LoanFormInput input) => switch (field) {
    LoanField.amount => _amountError(input),
    LoanField.interestRate => _interestRateError(input),
    LoanField.tenure => _tenureError(input),
  };

  LoanValidation validate(LoanFormInput input) {
    final errors = <LoanField, String>{};
    for (final field in LoanField.values) {
      final error = errorFor(field, input);
      if (error != null) errors[field] = error;
    }
    final principal = input.amount;
    final rate = input.interestRate;
    final tenureMonths = input.tenureValue == null
        ? null
        : input.tenureUnit.toMonths(input.tenureValue!);
    if (errors.isNotEmpty ||
        principal == null ||
        rate == null ||
        tenureMonths == null) {
      return LoanValidation(errors: errors);
    }
    return LoanValidation(
      errors: const {},
      request: LoanRequest(
        principal: principal,
        annualRatePercent: rate,
        tenureMonths: tenureMonths.round(),
      ),
    );
  }

  String? _amountError(LoanFormInput input) {
    if (input.amountText.trim().isEmpty) return 'Enter a loan amount';
    final amount = input.amount;
    if (amount == null) return 'Enter a valid number';
    if (amount <= 0) return 'Loan amount must be greater than 0';
    return null;
  }

  String? _interestRateError(LoanFormInput input) {
    if (input.interestRateText.trim().isEmpty) return 'Enter an interest rate';
    final rate = input.interestRate;
    if (rate == null) return 'Enter a valid number';
    if (rate < 0) return 'Interest rate cannot be negative';
    return null;
  }

  String? _tenureError(LoanFormInput input) {
    if (input.tenureText.trim().isEmpty) return 'Enter a loan tenure';
    final years = input.tenureValue;
    if (years == null) return 'Enter a valid number';
    if (years <= 0) return 'Loan tenure must be greater than 0';
    final months = input.tenureUnit.toMonths(years);
    if ((months - months.roundToDouble()).abs() > _monthTolerance) {
      return 'Tenure must be a whole number of months';
    }
    return null;
  }
}
