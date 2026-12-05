/// Upper bounds for user input. They keep every accepted value inside the range
/// that can be calculated exactly and formatted for display.
abstract final class LoanLimits {
  /// ₹10,00,00,00,00,000 (one lakh crore).
  static const double maxPrincipal = 1e12;

  static const double maxAnnualRatePercent = 100;

  /// 50 years.
  static const double maxTenureMonths = 600;
}
