import 'package:emi_cal/features/emi_calculator/domain/emi_calculator.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = EmiCalculator();

  /// Reference values were computed independently with arbitrary-precision decimals.
  group('EmiCalculator', () {
    test('matches the reference EMI for a 5-year personal loan', () {
      final result = calculator.calculate(
        const LoanRequest(
          principal: 1000000,
          annualRatePercent: 9,
          tenureMonths: 60,
        ),
      );

      expect(result.monthlyEmi, closeTo(20758.36, 0.01));
      expect(result.totalPayment, closeTo(1245501.31, 0.01));
      expect(result.totalInterest, closeTo(245501.31, 0.01));
    });

    test('matches the reference EMI for a 20-year home loan', () {
      final result = calculator.calculate(
        const LoanRequest(
          principal: 2500000,
          annualRatePercent: 8.5,
          tenureMonths: 240,
        ),
      );

      expect(result.monthlyEmi, closeTo(21695.58, 0.01));
      expect(result.totalPayment, closeTo(5206939.40, 0.01));
      expect(result.totalInterest, closeTo(2706939.40, 0.01));
    });

    test('matches the reference EMI for a one-year loan', () {
      final result = calculator.calculate(
        const LoanRequest(
          principal: 1000000,
          annualRatePercent: 9,
          tenureMonths: 12,
        ),
      );

      expect(result.monthlyEmi, closeTo(87451.48, 0.01));
      expect(result.totalInterest, closeTo(49417.72, 0.01));
    });

    test(
      'splits zero-interest loans into equal instalments with no interest',
      () {
        final result = calculator.calculate(
          const LoanRequest(
            principal: 1000000,
            annualRatePercent: 0,
            tenureMonths: 60,
          ),
        );

        expect(result.monthlyEmi, closeTo(16666.67, 0.01));
        expect(result.totalPayment, 1000000);
        expect(result.totalInterest, 0);
      },
    );

    test('total payment equals EMI multiplied by the number of months', () {
      final result = calculator.calculate(
        const LoanRequest(
          principal: 500000,
          annualRatePercent: 12,
          tenureMonths: 60,
        ),
      );

      expect(result.monthlyEmi, closeTo(11122.22, 0.01));
      expect(result.totalPayment, closeTo(result.monthlyEmi * 60, 0.000001));
      expect(result.totalPayment - result.totalInterest, closeTo(500000, 0.01));
    });

    test('principal share and interest share add up to 100 percent', () {
      final result = calculator.calculate(
        const LoanRequest(
          principal: 1000000,
          annualRatePercent: 9,
          tenureMonths: 60,
        ),
      );

      expect(result.principalShare + result.interestShare, closeTo(100, 1e-9));
      expect(result.principalShare, closeTo(80.3, 0.1));
    });

    test('zero-interest loan is entirely principal', () {
      final result = calculator.calculate(
        const LoanRequest(
          principal: 1000000,
          annualRatePercent: 0,
          tenureMonths: 60,
        ),
      );

      expect(result.principalShare, 100);
      expect(result.interestShare, 0);
    });

    test(
      'throws a calculation exception when the EMI cannot be represented',
      () {
        expect(
          () => calculator.calculate(
            const LoanRequest(
              principal: 1000000,
              annualRatePercent: 9,
              tenureMonths: 100000000,
            ),
          ),
          throwsA(isA<LoanCalculationException>()),
        );
      },
    );
  });

  group('EmiCalculator edge cases', () {
    const rates = [0.0, 0.01, 9.0, 100.0];
    const tenures = [1, 12, 600];

    for (final rate in rates) {
      for (final months in tenures) {
        test(
          'rate $rate% over $months months reconciles principal, interest and total',
          () {
            const principal = 1000000.0;
            final result = const EmiCalculator().calculate(
              LoanRequest(
                principal: principal,
                annualRatePercent: rate,
                tenureMonths: months,
              ),
            );

            expect(result.monthlyEmi.isFinite, isTrue);
            expect(result.totalInterest, greaterThanOrEqualTo(0));
            expect(
              result.totalPayment,
              closeTo(principal + result.totalInterest, 0.000001),
            );
            expect(
              result.totalPayment,
              closeTo(result.monthlyEmi * months, 0.01),
            );
            expect(
              result.principalShare + result.interestShare,
              closeTo(100, 1e-9),
            );
          },
        );
      }
    }

    test(
      'one-month loan at zero interest repays the principal in one instalment',
      () {
        final result = const EmiCalculator().calculate(
          const LoanRequest(
            principal: 50000,
            annualRatePercent: 0,
            tenureMonths: 1,
          ),
        );

        expect(result.monthlyEmi, 50000);
        expect(result.totalInterest, 0);
      },
    );

    test('maximum supported amount and tenure stay finite', () {
      final result = const EmiCalculator().calculate(
        const LoanRequest(
          principal: 1e12,
          annualRatePercent: 100,
          tenureMonths: 600,
        ),
      );

      expect(result.monthlyEmi.isFinite, isTrue);
      expect(result.totalPayment.isFinite, isTrue);
      expect(result.totalInterest, greaterThan(0));
    });

    test(
      'a total repayment that overflows is rejected instead of returned',
      () {
        expect(
          () => const EmiCalculator().calculate(
            const LoanRequest(
              principal: 1e308,
              annualRatePercent: 100,
              tenureMonths: 600,
            ),
          ),
          throwsA(isA<LoanCalculationException>()),
        );
      },
    );
  });
}
