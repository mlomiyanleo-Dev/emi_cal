import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/presentation/info_panel.dart';
import 'package:material_ui/material_ui.dart';

class CalculatorFooter extends StatelessWidget {
  const CalculatorFooter({super.key, required this.onPanelSelected});

  final ValueChanged<InfoPanel> onPanelSelected;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 912),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 4,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  minimumSize: const Size(0, 36),
                  textStyle: const TextStyle(fontSize: 10),
                ),
                onPressed: () => onPanelSelected(InfoPanel.howEmiWorks),
                child: Text(InfoPanel.howEmiWorks.title),
              ),
              Text(
                '© ${DateTime.now().year} Credit Samadhaan. All rights reserved.',
                style: const TextStyle(fontSize: 10, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
