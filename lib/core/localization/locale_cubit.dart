import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/locale_preference_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The app-wide language. Switching emits immediately, so every screen
/// rebuilds in the new language, and the choice is then saved.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({required this.store, required Locale initial}) : super(initial);

  final LocalePreferenceStore store;

  Future<void> select(Locale locale) async {
    final supported = AppLocales.fromLanguageCode(locale.languageCode);
    if (supported == null || supported == state) return;
    emit(supported);
    await store.write(supported.languageCode);
  }
}

/// The language to start with: the saved choice if it is still supported,
/// otherwise English.
Locale restoreLocale(LocalePreferenceStore store) =>
    AppLocales.fromLanguageCode(store.read()) ?? AppLocales.fallback;
