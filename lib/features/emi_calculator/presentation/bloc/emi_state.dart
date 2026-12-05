import 'package:emi_cal/features/emi_calculator/domain/calculation_failure.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_error.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_preset.dart';
import 'package:equatable/equatable.dart';

class EmiState extends Equatable {
  const EmiState({
    required this.presets,
    required this.selectedPreset,
    required this.input,
    this.fieldErrors = const {},
    this.breakdown,
    this.calculationFailure,
  });

  factory EmiState.initial(List<LoanPreset> presets) {
    return EmiState(
      presets: presets,
      selectedPreset: presets.last,
      input: const LoanFormInput(),
    );
  }

  final List<LoanPreset> presets;
  final LoanPreset selectedPreset;
  final LoanFormInput input;
  final Map<LoanField, LoanInputError> fieldErrors;
  final EmiBreakdown? breakdown;
  final CalculationFailure? calculationFailure;

  /// Results are not carried over: [copyWith] clears [breakdown] and
  /// [calculationFailure] unless they are passed explicitly, because any
  /// change to the form makes the previous result stale.
  EmiState copyWith({
    LoanFormInput? input,
    LoanPreset? selectedPreset,
    Map<LoanField, LoanInputError>? fieldErrors,
    EmiBreakdown? breakdown,
    CalculationFailure? calculationFailure,
  }) {
    return EmiState(
      presets: presets,
      selectedPreset: selectedPreset ?? this.selectedPreset,
      input: input ?? this.input,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      breakdown: breakdown,
      calculationFailure: calculationFailure,
    );
  }

  EmiState withFieldErrors(Map<LoanField, LoanInputError> errors) {
    return EmiState(
      presets: presets,
      selectedPreset: selectedPreset,
      input: input,
      fieldErrors: errors,
      breakdown: breakdown,
      calculationFailure: calculationFailure,
    );
  }

  @override
  List<Object?> get props => [
    presets,
    selectedPreset,
    input,
    fieldErrors,
    breakdown,
    calculationFailure,
  ];
}
