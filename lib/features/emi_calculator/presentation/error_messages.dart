import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/features/emi_calculator/domain/calculation_failure.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_error.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_limits.dart';

/// Localized text for a rejected field. Limits come from [LoanLimits], so the
/// message always matches the rule that was applied.
String loanInputErrorText(
  AppStrings strings,
  LoanInputError error,
  TenureUnit unit,
) {
  return switch (error) {
    LoanInputError.amountRequired => strings.t('validation.amount_required'),
    LoanInputError.amountNotPositive => strings.t(
      'validation.amount_not_positive',
    ),
    LoanInputError.amountTooLarge => strings.t('validation.amount_too_large', {
      'limit': formatRupees(LoanLimits.maxPrincipal),
    }),
    LoanInputError.rateRequired => strings.t('validation.rate_required'),
    LoanInputError.rateNegative => strings.t('validation.rate_negative'),
    LoanInputError.rateTooHigh => strings.t('validation.rate_too_high', {
      'limit': LoanLimits.maxAnnualRatePercent.toStringAsFixed(0),
    }),
    LoanInputError.tenureRequired => strings.t('validation.tenure_required'),
    LoanInputError.tenureNotPositive => strings.t(
      'validation.tenure_not_positive',
    ),
    LoanInputError.tenureTooLong =>
      unit == TenureUnit.years
          ? strings.t('validation.tenure_too_long_years', {
              'years': (LoanLimits.maxTenureMonths / 12).round().toString(),
            })
          : strings.t('validation.tenure_too_long_months', {
              'months': LoanLimits.maxTenureMonths.round().toString(),
            }),
    LoanInputError.tenureNotWholeMonths => strings.t(
      'validation.tenure_not_whole_months',
    ),
    LoanInputError.invalidNumber => strings.t('validation.invalid_number'),
  };
}

String calculationFailureText(AppStrings strings, CalculationFailure failure) {
  return switch (failure) {
    CalculationFailure.valuesTooLarge => strings.t(
      'calculation.values_too_large',
    ),
  };
}
