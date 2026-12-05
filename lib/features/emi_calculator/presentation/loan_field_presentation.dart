import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';

extension LoanFieldPresentation on LoanField {
  String label(AppStrings strings, TenureUnit unit) => switch (this) {
    LoanField.amount => strings.t('fields.amount.label'),
    LoanField.interestRate => strings.t('fields.rate.label'),
    LoanField.tenure => strings.t(
      unit == TenureUnit.years
          ? 'fields.tenure.years_label'
          : 'fields.tenure.months_label',
    ),
  };

  String placeholder(AppStrings strings) => switch (this) {
    LoanField.amount => strings.t('fields.amount.placeholder'),
    LoanField.interestRate => strings.t('fields.rate.placeholder'),
    LoanField.tenure => strings.t('fields.tenure.placeholder'),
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

  factory LoanSliderSpec.forField(
    LoanField field,
    TenureUnit unit,
    AppStrings strings,
  ) {
    return switch (field) {
      LoanField.amount => LoanSliderSpec(
        min: 500000,
        max: 10000000,
        step: 50000,
        marks: [
          strings.t('fields.amount.mark_5l'),
          strings.t('fields.amount.mark_20l'),
          strings.t('fields.amount.mark_50l'),
          strings.t('fields.amount.mark_1cr'),
        ],
        hint: strings.t('fields.amount.range_hint'),
        toText: (value) => groupIntegerDigits(value.round().toString()),
      ),
      LoanField.interestRate => LoanSliderSpec(
        min: 5,
        max: 20,
        step: 0.1,
        marks: const ['5%', '20%'],
        hint: strings.t('fields.rate.range_hint'),
        toText: (value) => formatInputNumber((value * 10).round() / 10),
      ),
      LoanField.tenure => LoanSliderSpec(
        min: 1,
        max: unit == TenureUnit.years ? 30 : 360,
        step: 1,
        marks: [
          '1',
          strings.t(
            unit == TenureUnit.years
                ? 'fields.tenure.mark_max_years'
                : 'fields.tenure.mark_max_months',
          ),
        ],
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
