import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_form_input.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_input_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = LoanInputValidator();

  group('LoanInputValidator', () {
    test('reports a required message for every blank field', () {
      final validation = validator.validate(const LoanFormInput());

      expect(validation.request, isNull);
      expect(validation.errors, {
        LoanField.amount: 'Enter a loan amount',
        LoanField.interestRate: 'Enter an interest rate',
        LoanField.tenure: 'Enter a loan tenure',
      });
    });

    test('rejects a zero loan amount', () {
      expect(
        validator.errorFor(
          LoanField.amount,
          const LoanFormInput(amountText: '0'),
        ),
        'Loan amount must be greater than 0',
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
        'Interest rate cannot be negative',
      );
    });

    test('rejects a zero tenure', () {
      expect(
        validator.errorFor(
          LoanField.tenure,
          const LoanFormInput(tenureText: '0'),
        ),
        'Loan tenure must be greater than 0',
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
        'Tenure must be a whole number of months',
      );
      expect(
        validator.errorFor(
          LoanField.tenure,
          const LoanFormInput(tenureText: '1.5', tenureUnit: TenureUnit.months),
        ),
        'Tenure must be a whole number of months',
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
}
