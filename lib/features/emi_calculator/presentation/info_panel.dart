enum InfoPanel {
  howEmiWorks(
    'How EMI Works',
    'An equated monthly instalment combines principal and interest into one payment. '
        'At 0% interest, divide the loan amount by the number of months.',
  ),
  amortization('Amortization', null),
  creditAssistance(
    'Credit Assistance',
    'Compare the estimated monthly payment, total interest, and lender fees before choosing a loan. '
        'This calculator does not assess credit eligibility.',
  ),
  consultExpert(
    'Consult an Expert',
    'Expert booking is not available in this calculator. '
        'Save your loan amount, estimated EMI, and repayment term to discuss with an adviser.',
  );

  const InfoPanel(this.title, this.body);

  final String title;

  /// Null for panels whose content is computed from the current result.
  final String? body;
}
