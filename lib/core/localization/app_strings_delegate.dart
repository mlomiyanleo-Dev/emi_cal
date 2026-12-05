import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/core/localization/translation_catalog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Provides [AppStrings] through Flutter's Localizations mechanism. The
/// catalog is already in memory, so loading completes synchronously.
class AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppStringsDelegate(this.catalog);

  final TranslationCatalog catalog;

  @override
  bool isSupported(Locale locale) => AppLocales.isSupported(locale);

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture(catalog.forLocale(locale));

  @override
  bool shouldReload(AppStringsDelegate old) => old.catalog != catalog;
}
