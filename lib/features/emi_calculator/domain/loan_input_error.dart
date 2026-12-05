/// Why a loan form field was rejected. The domain reports these codes only;
/// the presentation layer turns them into localized text.
enum LoanInputError {
  amountRequired,
  amountNotPositive,
  amountTooLarge,
  rateRequired,
  rateNegative,
  rateTooHigh,
  tenureRequired,
  tenureNotPositive,
  tenureTooLong,
  tenureNotWholeMonths,
  invalidNumber,
}
