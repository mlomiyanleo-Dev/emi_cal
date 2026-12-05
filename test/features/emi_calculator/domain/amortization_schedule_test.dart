import 'package:emi_cal/features/emi_calculator/domain/amortization_schedule.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_calculator.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_request.dart';
import 'package:flutter_test/flutter_test.dart';

EmiBreakdown _breakdown({required double rate, required int months}) {
  return const EmiCalculator().calculate(
    LoanRequest(
      principal: 1000000,
      annualRatePercent: rate,
      tenureMonths: months,
    ),
  );
}

void main() {
  group('buildAmortizationSchedule', () {
    test(
      'clears the balance in the final month and repays the full principal',
      () {
        final breakdown = _breakdown(rate: 9, months: 60);
        final rows = buildAmortizationSchedule(breakdown, limit: 360);

        expect(rows, hasLength(60));
        expect(rows.last.closingBalance, 0);
        final principalRepaid = rows.fold<double>(
          0,
          (sum, row) => sum + row.principalPaid,
        );
        expect(principalRepaid, closeTo(1000000, 0.01));
      },
    );

    test('first month interest is the principal times the monthly rate', () {
      final rows = buildAmortizationSchedule(
        _breakdown(rate: 9, months: 60),
        limit: 360,
      );

      expect(rows.first.interestPaid, closeTo(7500, 0.000001));
      expect(
        rows.first.principalPaid + rows.first.interestPaid,
        closeTo(20758.36, 0.01),
      );
    });

    test('pays no interest on a zero-rate loan', () {
      final rows = buildAmortizationSchedule(
        _breakdown(rate: 0, months: 12),
        limit: 360,
      );

      expect(rows.every((row) => row.interestPaid == 0), isTrue);
      expect(rows.last.closingBalance, 0);
    });

    test('caps the number of rows at the limit', () {
      final rows = buildAmortizationSchedule(
        _breakdown(rate: 9, months: 240),
        limit: 36,
      );

      expect(rows, hasLength(36));
      expect(rows.last.month, 36);
      expect(rows.last.closingBalance, greaterThan(0));
    });
  });

  group('buildAmortizationSchedule edge cases', () {
    test('one-month schedule repays the whole principal in the single row', () {
      final breakdown = const EmiCalculator().calculate(
        const LoanRequest(
          principal: 50000,
          annualRatePercent: 9,
          tenureMonths: 1,
        ),
      );
      final rows = buildAmortizationSchedule(breakdown, limit: 360);

      expect(rows, hasLength(1));
      expect(rows.single.principalPaid, closeTo(50000, 0.01));
      expect(rows.single.closingBalance, 0);
    });

    test('no row ever has a negative balance', () {
      final breakdown = _breakdown(rate: 100, months: 600);
      final rows = buildAmortizationSchedule(breakdown, limit: 600);

      expect(rows.every((row) => row.closingBalance >= 0), isTrue);
      expect(rows.every((row) => row.principalPaid >= 0), isTrue);
    });

    test('schedule totals reconcile with the calculated breakdown', () {
      final breakdown = _breakdown(rate: 12, months: 240);
      final rows = buildAmortizationSchedule(breakdown, limit: 360);
      final interest = rows.fold<double>(
        0,
        (sum, row) => sum + row.interestPaid,
      );

      expect(rows, hasLength(240));
      expect(interest, closeTo(breakdown.totalInterest, 0.01));
    });
  });
}
