import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/core/localization/app_strings_delegate.dart';
import 'package:emi_cal/core/localization/locale_cubit.dart';
import 'package:emi_cal/core/localization/locale_preference_store.dart';
import 'package:emi_cal/core/localization/translation_catalog.dart';
import 'package:emi_cal/core/theme/app_theme.dart';
import 'package:emi_cal/features/emi_calculator/presentation/emi_calculator_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class EmiCalculatorApp extends StatelessWidget {
  const EmiCalculatorApp({
    super.key,
    required this.catalog,
    required this.store,
    required this.initialLocale,
  });

  final TranslationCatalog catalog;
  final LocalePreferenceStore store;
  final Locale initialLocale;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocaleCubit(store: store, initial: initialLocale),
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            onGenerateTitle: (context) => context.strings.t('app.title'),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(languageCode: locale.languageCode),
            locale: locale,
            supportedLocales: AppLocales.all,
            localizationsDelegates: [
              AppStringsDelegate(catalog),
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const EmiCalculatorScreen(),
          );
        },
      ),
    );
  }
}
