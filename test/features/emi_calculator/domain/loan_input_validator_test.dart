import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_error.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = LoanInputValidator();

  group('LoanInputValidator', () {
    test('reports a required message for every blank field', () {
      final validation = validator.validate(const LoanFormInput());

      expect(validation.request, isNull);
      expect(validation.errors, {
        LoanField.amount: LoanInputError.amountRequired,
        LoanField.interestRate: LoanInputError.rateRequired,
        LoanField.tenure: LoanInputError.tenureRequired,
      });
    });

    test('rejects a zero loan amount', () {
      expect(
        validator.errorFor(
          LoanField.amount,
          const LoanFormInput(amountText: '0'),
        ),
        LoanInputError.amountNotPositive,
      );
    });

    test('accepts a zero interest rate but rejects a negative one', () {
      expect(
        validator.errorFor(
          LoanField.interestRate,
          const LoanFormInput(interestRateText: '0'),
        ),
        isNull,
      );
      expect(
        validator.errorFor(
          LoanField.interestRate,
          const LoanFormInput(interestRateText: '-1'),
        ),
        LoanInputError.rateNegative,
      );
    });

    test('rejects a zero tenure', () {
      expect(
        validator.errorFor(
          LoanField.tenure,
          const LoanFormInput(tenureText: '0'),
        ),
        LoanInputError.tenureNotPositive,
      );
    });

    test('accepts fractional years that resolve to whole months', () {
      expect(
        validator.errorFor(
          LoanField.tenure,
          const LoanFormInput(tenureText: '1.5'),
        ),
        isNull,
      );
    });

    test('rejects a tenure that does not resolve to whole months', () {
      expect(
        validator.errorFor(
          LoanField.tenure,
          const LoanFormInput(tenureText: '1.1'),
        ),
        LoanInputError.tenureNotWholeMonths,
      );
      expect(
        validator.errorFor(
          LoanField.tenure,
          const LoanFormInput(tenureText: '1.5', tenureUnit: TenureUnit.months),
        ),
        LoanInputError.tenureNotWholeMonths,
      );
    });

    test('builds a calculation request from grouped input in whole months', () {
      final validation = validator.validate(
        const LoanFormInput(
          amountText: '10,00,000',
          interestRateText: '9',
          tenureText: '5',
        ),
      );

      expect(validation.errors, isEmpty);
      expect(validation.request?.principal, 1000000);
      expect(validation.request?.annualRatePercent, 9);
      expect(validation.request?.tenureMonths, 60);
    });
  });

  group('LoanInputValidator limits and edge cases', () {
    final cases =
        <
          ({
            String name,
            LoanFormInput input,
            LoanField field,
            LoanInputError? error,
          })
        >[
          (
            name: 'amount exactly at the limit',
            input: LoanFormInput(
              amountText: '10,00,00,00,00,000',
              interestRateText: '9',
              tenureText: '5',
            ),
            field: LoanField.amount,
            error: null,
          ),
          (
            name: 'amount above the limit',
            input: LoanFormInput(
              amountText: '10,00,00,00,00,001',
              interestRateText: '9',
              tenureText: '5',
            ),
            field: LoanField.amount,
            error: LoanInputError.amountTooLarge,
          ),
          (
            name: 'amount with trailing decimals',
            input: LoanFormInput(
              amountText: '50000.50',
              interestRateText: '9',
              tenureText: '5',
            ),
            field: LoanField.amount,
            error: null,
          ),
          (
            name: 'amount of only a decimal point',
            input: LoanFormInput(
              amountText: '.',
              interestRateText: '9',
              tenureText: '5',
            ),
            field: LoanField.amount,
            error: LoanInputError.invalidNumber,
          ),
          (
            name: 'amount with a decimal and no digits before it',
            input: LoanFormInput(
              amountText: '.5',
              interestRateText: '9',
              tenureText: '5',
            ),
            field: LoanField.amount,
            error: null,
          ),
          (
            name: 'rate exactly at the limit',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '100',
              tenureText: '5',
            ),
            field: LoanField.interestRate,
            error: null,
          ),
          (
            name: 'rate above the limit',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '100.1',
              tenureText: '5',
            ),
            field: LoanField.interestRate,
            error: LoanInputError.rateTooHigh,
          ),
          (
            name: 'zero rate is allowed',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '0',
              tenureText: '5',
            ),
            field: LoanField.interestRate,
            error: null,
          ),
          (
            name: 'rate with two decimal points',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9.5.5',
              tenureText: '5',
            ),
            field: LoanField.interestRate,
            error: LoanInputError.invalidNumber,
          ),
          (
            name: 'years at the limit',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9',
              tenureText: '50',
            ),
            field: LoanField.tenure,
            error: null,
          ),
          (
            name: 'years above the limit',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9',
              tenureText: '50.1',
            ),
            field: LoanField.tenure,
            error: LoanInputError.tenureTooLong,
          ),
          (
            name: 'months at the limit',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9',
              tenureText: '600',
              tenureUnit: TenureUnit.months,
            ),
            field: LoanField.tenure,
            error: null,
          ),
          (
            name: 'months above the limit',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9',
              tenureText: '601',
              tenureUnit: TenureUnit.months,
            ),
            field: LoanField.tenure,
            error: LoanInputError.tenureTooLong,
          ),
          (
            name: 'tenure that overflows when converted to months',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9',
              tenureText: '17976931348623157${'0' * 291}',
            ),
            field: LoanField.tenure,
            error: LoanInputError.tenureTooLong,
          ),
          (
            name: 'tenure of a single month',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9',
              tenureText: '1',
              tenureUnit: TenureUnit.months,
            ),
            field: LoanField.tenure,
            error: null,
          ),
          (
            name: 'tenure with a leading decimal point',
            input: LoanFormInput(
              amountText: '100000',
              interestRateText: '9',
              tenureText: '.5',
            ),
            field: LoanField.tenure,
            error: null,
          ),
        ];

    for (final testCase in cases) {
      test(testCase.name, () {
        expect(
          const LoanInputValidator().errorFor(testCase.field, testCase.input),
          testCase.error,
        );
      });
    }

    test('an overflowing tenure is reported as a field error, not thrown', () {
      final input = LoanFormInput(
        amountText: '100000',
        interestRateText: '9',
        tenureText: '17976931348623157${'0' * 291}',
      );
      expect(() => const LoanInputValidator().validate(input), returnsNormally);
      expect(const LoanInputValidator().validate(input).request, isNull);
    });
  });
}
