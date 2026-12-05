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
}
