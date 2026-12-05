import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_preset.dart';

sealed class EmiEvent {
  const EmiEvent();
}

final class LoanFieldChanged extends EmiEvent {
  const LoanFieldChanged(this.field, this.text);

  final LoanField field;
  final String text;
}

final class LoanFieldBlurred extends EmiEvent {
  const LoanFieldBlurred(this.field);

  final LoanField field;
}

final class TenureUnitChanged extends EmiEvent {
  const TenureUnitChanged(this.unit);

  final TenureUnit unit;
}

final class LoanPresetSelected extends EmiEvent {
  const LoanPresetSelected(this.preset);

  final LoanPreset preset;
}

final class CalculateEmiRequested extends EmiEvent {
  const CalculateEmiRequested();
}

final class EmiFormReset extends EmiEvent {
  const EmiFormReset();
}
