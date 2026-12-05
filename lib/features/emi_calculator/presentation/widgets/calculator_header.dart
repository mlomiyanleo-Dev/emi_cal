import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/presentation/info_panel.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/app_logo.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/language_selector.dart';
import 'package:material_ui/material_ui.dart';

class CalculatorHeader extends StatelessWidget {
  const CalculatorHeader({super.key, required this.onPanelSelected});

  final ValueChanged<InfoPanel> onPanelSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 912),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 4,
              children: [
                const _Brand(),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    const _CurrentPageLabel(),
                    for (final panel in InfoPanel.values.where(
                      (panel) => panel != InfoPanel.consultExpert,
                    ))
                      _NavButton(
                        label: context.strings.t(panel.titleKey),
                        onPressed: () => onPanelSelected(panel),
                      ),
                    _ConsultButton(
                      onPressed: () => onPanelSelected(InfoPanel.consultExpert),
                    ),
                    const LanguageSelector(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(),
        SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.t('brand.title'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                strings.t('brand.subtitle'),
                style: const TextStyle(fontSize: 10, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrentPageLabel extends StatelessWidget {
  const _CurrentPageLabel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Text(
        context.strings.t('nav.emi_calculator'),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.teal,
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.muted,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        textStyle: const TextStyle(fontSize: 11),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class _ConsultButton extends StatelessWidget {
  const _ConsultButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.fieldBorder),
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        textStyle: const TextStyle(fontSize: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      onPressed: onPressed,
      child: Text(context.strings.t(InfoPanel.consultExpert.titleKey)),
    );
  }
}
