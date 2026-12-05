import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/core/localization/locale_cubit.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Compact language menu. The current language is shown on the button, and
/// the selected entry is highlighted in the menu.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, current) {
        final strings = context.strings;
        return PopupMenuButton<Locale>(
          tooltip: strings.t('brand.language'),
          initialValue: current,
          onSelected: (locale) => context.read<LocaleCubit>().select(locale),
          itemBuilder: (context) => [
            for (final locale in AppLocales.all)
              PopupMenuItem<Locale>(
                value: locale,
                child: _LanguageOption(
                  label: AppLocales.nativeName(locale),
                  isSelected: locale.languageCode == current.languageCode,
                ),
              ),
          ],
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.fieldBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, size: 14, color: AppColors.muted),
                const SizedBox(width: 6),
                Text(
                  AppLocales.nativeName(current),
                  style: const TextStyle(fontSize: 11, color: AppColors.ink),
                ),
                const Icon(
                  Icons.arrow_drop_down,
                  size: 16,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({required this.label, required this.isSelected});

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 18,
          child: isSelected
              ? const Icon(Icons.check, size: 16, color: AppColors.teal)
              : null,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? AppColors.teal : AppColors.ink,
          ),
        ),
      ],
    );
  }
}
