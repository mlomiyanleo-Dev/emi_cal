import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/features/emi_calculator/data/loan_preset_repository.dart';
import 'package:emi_cal/features/emi_calculator/domain/calculation_failure.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_calculator.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_error.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_validator.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_event.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the loan form state and turns user events into validated calculations.
/// It plays the ViewModel role: widgets render [EmiState] and only dispatch events.
class EmiBloc extends Bloc<EmiEvent, EmiState> {
  EmiBloc({
    this.calculator = const EmiCalculator(),
    this.validator = const LoanInputValidator(),
    LoanPresetRepository presetRepository = const LoanPresetRepository(),
  }) : super(EmiState.initial(presetRepository.loadPresets())) {
    on<LoanFieldChanged>(_onFieldChanged);
    on<LoanFieldBlurred>(_onFieldBlurred);
    on<TenureUnitChanged>(_onTenureUnitChanged);
    on<LoanPresetSelected>(_onPresetSelected);
    on<CalculateEmiRequested>(_onCalculateRequested);
    on<EmiFormReset>(_onFormReset);
  }

  final EmiCalculator calculator;
  final LoanInputValidator validator;

  void _onFieldChanged(LoanFieldChanged event, Emitter<EmiState> emit) {
    final input = state.input.withText(event.field, event.text);
    emit(
      state.copyWith(
        input: input,
        selectedPreset: state.presets.last,
        fieldErrors: _errorsAfterEdit(event.field, input),
      ),
    );
  }

  void _onFieldBlurred(LoanFieldBlurred event, Emitter<EmiState> emit) {
    emit(state.withFieldErrors(_errorsAfterBlur(event.field, state.input)));
  }

  void _onTenureUnitChanged(TenureUnitChanged event, Emitter<EmiState> emit) {
    final current = state.input;
    if (event.unit == current.tenureUnit) return;

    final value = current.tenureValue;
    final convertedText = value == null
        ? current.tenureText
        : formatInputNumber(
            event.unit.fromMonths(current.tenureUnit.toMonths(value)),
          );
    final input = current.copyWith(
      tenureUnit: event.unit,
      tenureText: convertedText,
    );
    emit(
      state.copyWith(
        input: input,
        selectedPreset: state.presets.last,
        fieldErrors: _errorsAfterEdit(LoanField.tenure, input),
      ),
    );
  }

  void _onPresetSelected(LoanPresetSelected event, Emitter<EmiState> emit) {
    final preset = event.preset;
    emit(
      state.copyWith(
        input: LoanFormInput(
          amountText: groupIntegerDigits(formatInputNumber(preset.principal)),
          interestRateText: formatInputNumber(preset.annualRatePercent),
          tenureText: preset.tenureYears.toString(),
        ),
        selectedPreset: preset,
        fieldErrors: const {},
      ),
    );
  }

  void _onCalculateRequested(
    CalculateEmiRequested event,
    Emitter<EmiState> emit,
  ) {
    final validation = validator.validate(state.input);
    final request = validation.request;
    if (request == null) {
      emit(state.copyWith(fieldErrors: validation.errors));
      return;
    }

    try {
      final breakdown = calculator.calculate(request);
      emit(state.copyWith(breakdown: breakdown, fieldErrors: const {}));
    } on LoanCalculationException {
      // The exception message is for developers only; the UI shows a
      // localized message for this failure code.
      emit(
        state.copyWith(
          calculationFailure: CalculationFailure.valuesTooLarge,
          fieldErrors: const {},
        ),
      );
    }
  }

  void _onFormReset(EmiFormReset event, Emitter<EmiState> emit) {
    emit(EmiState.initial(state.presets));
  }

  /// While typing, an error is refreshed only if it is already visible, so a
  /// field does not complain before the user has left it.
  Map<LoanField, LoanInputError> _errorsAfterEdit(
    LoanField field,
    LoanFormInput input,
  ) {
    return _errorsFor(field, input, showIfInvalid: false);
  }

  Map<LoanField, LoanInputError> _errorsAfterBlur(
    LoanField field,
    LoanFormInput input,
  ) {
    return _errorsFor(field, input, showIfInvalid: true);
  }

  Map<LoanField, LoanInputError> _errorsFor(
    LoanField field,
    LoanFormInput input, {
    required bool showIfInvalid,
  }) {
    final errors = Map<LoanField, LoanInputError>.of(state.fieldErrors);
    final error = validator.errorFor(field, input);
    if (error == null) {
      errors.remove(field);
    } else if (showIfInvalid || errors.containsKey(field)) {
      errors[field] = error;
    }
    return errors;
  }
}
