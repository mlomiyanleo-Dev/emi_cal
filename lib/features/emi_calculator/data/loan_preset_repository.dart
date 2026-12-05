import 'package:emi_cal/features/emi_calculator/domain/loan_preset.dart';

/// Source of the quick-select loan types. The last preset is the custom loan,
/// which is also the state the form returns to after editing or reset.
class LoanPresetRepository {
  const LoanPresetRepository();

  List<LoanPreset> loadPresets() => const [
    LoanPreset(
      labelKey: 'presets.home',
      principal: 2500000,
      annualRatePercent: 8.5,
      tenureYears: 20,
    ),
    LoanPreset(
      labelKey: 'presets.personal',
      principal: 500000,
      annualRatePercent: 12,
      tenureYears: 5,
    ),
    LoanPreset(
      labelKey: 'presets.car',
      principal: 800000,
      annualRatePercent: 9.5,
      tenureYears: 5,
    ),
    LoanPreset(
      labelKey: 'presets.custom',
      principal: 1000000,
      annualRatePercent: 9,
      tenureYears: 5,
    ),
  ];
}
