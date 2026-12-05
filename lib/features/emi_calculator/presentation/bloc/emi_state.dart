import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_preset.dart';
import 'package:equatable/equatable.dart';

class EmiState extends Equatable {
  const EmiState({
    required this.presets,
    required this.selectedPreset,
    required this.input,
    this.fieldErrors = const {},
    this.breakdown,
    this.calculationError,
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
  final Map<LoanField, String> fieldErrors;
  final EmiBreakdown? breakdown;
  final String? calculationError;

  /// Results are not carried over: [copyWith] clears [breakdown] and
  /// [calculationError] unless they are passed explicitly, because any
  /// change to the form makes the previous result stale.
  EmiState copyWith({
    LoanFormInput? input,
    LoanPreset? selectedPreset,
    Map<LoanField, String>? fieldErrors,
    EmiBreakdown? breakdown,
    String? calculationError,
  }) {
    return EmiState(
      presets: presets,
      selectedPreset: selectedPreset ?? this.selectedPreset,
      input: input ?? this.input,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      breakdown: breakdown,
      calculationError: calculationError,
    );
  }

  EmiState withFieldErrors(Map<LoanField, String> errors) {
    return EmiState(
      presets: presets,
      selectedPreset: selectedPreset,
      input: input,
      fieldErrors: errors,
      breakdown: breakdown,
      calculationError: calculationError,
    );
  }

  @override
  List<Object?> get props => [
    presets,
    selectedPreset,
    input,
    fieldErrors,
    breakdown,
    calculationError,
  ];
}
