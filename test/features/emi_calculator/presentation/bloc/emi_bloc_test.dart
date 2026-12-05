import 'package:bloc_test/bloc_test.dart';
import 'package:emi_cal/features/emi_calculator/data/loan_preset_repository.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_error.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_bloc.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_event.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const presets = LoanPresetRepository();

  void fillPersonalLoan(EmiBloc bloc) {
    bloc
      ..add(const LoanFieldChanged(LoanField.amount, '10,00,000'))
      ..add(const LoanFieldChanged(LoanField.interestRate, '9'))
      ..add(const LoanFieldChanged(LoanField.tenure, '5'));
  }

  group('EmiBloc', () {
    blocTest<EmiBloc, EmiState>(
      'starts with a blank custom-loan form and no result',
      build: EmiBloc.new,
      verify: (bloc) {
        expect(bloc.state.input, const LoanFormInput());
        expect(bloc.state.selectedPreset, presets.loadPresets().last);
        expect(bloc.state.breakdown, isNull);
        expect(bloc.state.fieldErrors, isEmpty);
      },
    );

    blocTest<EmiBloc, EmiState>(
      'reports a required message for every field when calculating a blank form',
      build: EmiBloc.new,
      act: (bloc) => bloc.add(const CalculateEmiRequested()),
      verify: (bloc) {
        expect(bloc.state.fieldErrors, hasLength(3));
        expect(bloc.state.breakdown, isNull);
      },
    );

    blocTest<EmiBloc, EmiState>(
      'calculates the breakdown for valid input',
      build: EmiBloc.new,
      act: (bloc) {
        fillPersonalLoan(bloc);
        bloc.add(const CalculateEmiRequested());
      },
      verify: (bloc) {
        final breakdown = bloc.state.breakdown;
        expect(bloc.state.fieldErrors, isEmpty);
        expect(breakdown?.monthlyEmi, closeTo(20758.36, 0.01));
        expect(breakdown?.totalInterest, closeTo(245501.31, 0.01));
      },
    );

    blocTest<EmiBloc, EmiState>(
      'calculates a zero-interest loan as principal divided by months',
      build: EmiBloc.new,
      act: (bloc) {
        bloc
          ..add(const LoanFieldChanged(LoanField.amount, '1,20,000'))
          ..add(const LoanFieldChanged(LoanField.interestRate, '0'))
          ..add(const LoanFieldChanged(LoanField.tenure, '1'))
          ..add(const CalculateEmiRequested());
      },
      verify: (bloc) {
        expect(bloc.state.breakdown?.monthlyEmi, closeTo(10000, 0.000001));
        expect(bloc.state.breakdown?.totalInterest, 0);
      },
    );

    blocTest<EmiBloc, EmiState>(
      'editing a field after a result discards the stale result',
      build: EmiBloc.new,
      act: (bloc) {
        fillPersonalLoan(bloc);
        bloc
          ..add(const CalculateEmiRequested())
          ..add(const LoanFieldChanged(LoanField.amount, '20,00,000'));
      },
      verify: (bloc) => expect(bloc.state.breakdown, isNull),
    );

    blocTest<EmiBloc, EmiState>(
      'blurring a field validates only that field and keeps the result',
      build: EmiBloc.new,
      act: (bloc) {
        fillPersonalLoan(bloc);
        bloc
          ..add(const CalculateEmiRequested())
          ..add(const LoanFieldChanged(LoanField.interestRate, ''))
          ..add(const LoanFieldBlurred(LoanField.interestRate))
          ..add(const LoanFieldBlurred(LoanField.amount));
      },
      verify: (bloc) {
        expect(bloc.state.fieldErrors, {
          LoanField.interestRate: LoanInputError.rateRequired,
        });
      },
    );

    blocTest<EmiBloc, EmiState>(
      'changing the tenure unit converts the value and keeps the loan length',
      build: EmiBloc.new,
      act: (bloc) {
        bloc
          ..add(const LoanFieldChanged(LoanField.tenure, '5'))
          ..add(const TenureUnitChanged(TenureUnit.months));
      },
      verify: (bloc) {
        expect(bloc.state.input.tenureText, '60');
        expect(bloc.state.input.tenureUnit, TenureUnit.months);
      },
    );

    blocTest<EmiBloc, EmiState>(
      'selecting a preset fills the form and clears previous errors',
      build: EmiBloc.new,
      act: (bloc) {
        bloc.add(const CalculateEmiRequested());
        bloc.add(LoanPresetSelected(presets.loadPresets().first));
      },
      verify: (bloc) {
        expect(bloc.state.selectedPreset.labelKey, 'presets.home');
        expect(bloc.state.input.amountText, '25,00,000');
        expect(bloc.state.input.interestRateText, '8.5');
        expect(bloc.state.input.tenureText, '20');
        expect(bloc.state.fieldErrors, isEmpty);
      },
    );

    blocTest<EmiBloc, EmiState>(
      'calculates a result for a selected preset',
      build: EmiBloc.new,
      act: (bloc) {
        bloc
          ..add(LoanPresetSelected(presets.loadPresets().first))
          ..add(const CalculateEmiRequested());
      },
      verify: (bloc) {
        expect(bloc.state.breakdown?.monthlyEmi, closeTo(21695.58, 0.01));
      },
    );

    blocTest<EmiBloc, EmiState>(
      'rejects a tenure beyond the supported limit without throwing',
      build: EmiBloc.new,
      act: (bloc) {
        bloc
          ..add(const LoanFieldChanged(LoanField.amount, '10,00,000'))
          ..add(const LoanFieldChanged(LoanField.interestRate, '9'))
          ..add(const TenureUnitChanged(TenureUnit.months))
          ..add(const LoanFieldChanged(LoanField.tenure, '100000000'))
          ..add(const CalculateEmiRequested());
      },
      verify: (bloc) {
        expect(bloc.state.breakdown, isNull);
        expect(bloc.state.calculationFailure, isNull);
        expect(
          bloc.state.fieldErrors[LoanField.tenure],
          LoanInputError.tenureTooLong,
        );
      },
    );

    blocTest<EmiBloc, EmiState>(
      'repeated calculate presses produce the same result',
      build: EmiBloc.new,
      act: (bloc) {
        fillPersonalLoan(bloc);
        bloc
          ..add(const CalculateEmiRequested())
          ..add(const CalculateEmiRequested())
          ..add(const CalculateEmiRequested());
      },
      verify: (bloc) {
        expect(bloc.state.breakdown?.monthlyEmi, closeTo(20758.36, 0.01));
        expect(bloc.state.fieldErrors, isEmpty);
      },
    );

    blocTest<EmiBloc, EmiState>(
      'converts the tenure value when the unit changes',
      build: EmiBloc.new,
      act: (bloc) {
        bloc
          ..add(const LoanFieldChanged(LoanField.tenure, '1.1'))
          ..add(const TenureUnitChanged(TenureUnit.months));
      },
      verify: (bloc) {
        expect(bloc.state.input.tenureText, '13.2');
        expect(bloc.state.input.tenureUnit, TenureUnit.months);
      },
    );

    blocTest<EmiBloc, EmiState>(
      'reset returns the form to its initial state',
      build: EmiBloc.new,
      act: (bloc) {
        fillPersonalLoan(bloc);
        bloc
          ..add(const CalculateEmiRequested())
          ..add(const EmiFormReset());
      },
      verify: (bloc) {
        expect(bloc.state.input, const LoanFormInput());
        expect(bloc.state.selectedPreset, presets.loadPresets().last);
        expect(bloc.state.breakdown, isNull);
      },
    );
  });
}
