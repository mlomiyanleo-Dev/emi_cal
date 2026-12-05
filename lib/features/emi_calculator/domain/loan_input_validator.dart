import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_error.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_limits.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_request.dart';

class LoanValidation {
  const LoanValidation({required this.errors, this.request});

  /// Error code per invalid field. Empty when the input is valid.
  final Map<LoanField, LoanInputError> errors;

  /// Calculation input, present only when [errors] is empty.
  final LoanRequest? request;
}

class LoanInputValidator {
  const LoanInputValidator();

  static const _monthTolerance = 1e-3;

  LoanInputError? errorFor(LoanField field, LoanFormInput input) =>
      switch (field) {
        LoanField.amount => _amountError(input),
        LoanField.interestRate => _interestRateError(input),
        LoanField.tenure => _tenureError(input),
      };

  LoanValidation validate(LoanFormInput input) {
    final errors = <LoanField, LoanInputError>{};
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

  LoanInputError? _amountError(LoanFormInput input) {
    if (input.amountText.trim().isEmpty) return LoanInputError.amountRequired;
    final amount = input.amount;
    if (amount == null) return LoanInputError.invalidNumber;
    if (amount <= 0) return LoanInputError.amountNotPositive;
    if (amount > LoanLimits.maxPrincipal) return LoanInputError.amountTooLarge;
    return null;
  }

  LoanInputError? _interestRateError(LoanFormInput input) {
    if (input.interestRateText.trim().isEmpty) {
      return LoanInputError.rateRequired;
    }
    final rate = input.interestRate;
    if (rate == null) return LoanInputError.invalidNumber;
    if (rate < 0) return LoanInputError.rateNegative;
    if (rate > LoanLimits.maxAnnualRatePercent) {
      return LoanInputError.rateTooHigh;
    }
    return null;
  }

  LoanInputError? _tenureError(LoanFormInput input) {
    if (input.tenureText.trim().isEmpty) return LoanInputError.tenureRequired;
    final years = input.tenureValue;
    if (years == null) return LoanInputError.invalidNumber;
    if (years <= 0) return LoanInputError.tenureNotPositive;
    final months = input.tenureUnit.toMonths(years);
    // Written as a negated comparison so that NaN and infinity are rejected too.
    if (!(months <= LoanLimits.maxTenureMonths + _monthTolerance)) {
      return LoanInputError.tenureTooLong;
    }
    if ((months - months.roundToDouble()).abs() > _monthTolerance) {
      return LoanInputError.tenureNotWholeMonths;
    }
    return null;
  }
}
