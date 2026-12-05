/// Informational panels opened from the header and footer. Each holds the
/// translation keys for its title and, when it has static content, its body.
enum InfoPanel {
  howEmiWorks(
    titleKey: 'info.how_emi_works.title',
    bodyKey: 'info.how_emi_works.body',
  ),
  amortization(titleKey: 'info.amortization.title', bodyKey: null),
  creditAssistance(
    titleKey: 'info.credit_assistance.title',
    bodyKey: 'info.credit_assistance.body',
  ),
  consultExpert(
    titleKey: 'info.consult_expert.title',
    bodyKey: 'info.consult_expert.body',
  );

  const InfoPanel({required this.titleKey, required this.bodyKey});

  final String titleKey;

  /// Null for panels whose content is computed from the current result.
  final String? bodyKey;
}
