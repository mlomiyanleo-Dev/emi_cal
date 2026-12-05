enum LoanField { amount, interestRate, tenure }

enum TenureUnit { years, months }

extension TenureUnitConversion on TenureUnit {
  double toMonths(double value) => switch (this) {
    TenureUnit.years => value * 12,
    TenureUnit.months => value,
  };

  double fromMonths(double months) => switch (this) {
    TenureUnit.years => months / 12,
    TenureUnit.months => months,
  };
}
