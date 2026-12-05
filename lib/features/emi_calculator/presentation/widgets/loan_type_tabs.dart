import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_preset.dart';
import 'package:material_ui/material_ui.dart';
import 'package:emi_cal/core/localization/app_strings.dart';

class LoanTypeTabs extends StatelessWidget {
  const LoanTypeTabs({
    super.key,
    required this.presets,
    required this.selected,
    required this.onSelected,
  });

  final List<LoanPreset> presets;
  final LoanPreset selected;
  final ValueChanged<LoanPreset> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.strings.t('card.loan_type_tabs'),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: AppColors.segmentTrack,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              for (final preset in presets)
                Expanded(
                  child: _PresetTab(
                    label: context.strings.t(preset.labelKey),
                    isSelected: preset == selected,
                    onTap: () => onSelected(preset),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PresetTab extends StatelessWidget {
  const _PresetTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: onTap,
        child: Container(
          height: 28,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? AppColors.card : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
