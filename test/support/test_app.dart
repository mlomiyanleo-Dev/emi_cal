import 'dart:io';

import 'package:emi_cal/app.dart';
import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/locale_preference_store.dart';
import 'package:emi_cal/core/localization/translation_catalog.dart';
import 'package:flutter/widgets.dart';

/// Reads the real translation files from the project, as the app does.
TranslationCatalog loadTestCatalog() => TranslationCatalog.fromJson(
  english: File(TranslationCatalog.englishAsset).readAsStringSync(),
  hindi: File(TranslationCatalog.hindiAsset).readAsStringSync(),
);

class FakeLocalePreferenceStore implements LocalePreferenceStore {
  FakeLocalePreferenceStore([this.stored]);

  String? stored;
  final List<String> writes = [];

  @override
  String? read() => stored;

  @override
  Future<bool> write(String languageCode) async {
    writes.add(languageCode);
    stored = languageCode;
    return true;
  }
}

Widget testApp({
  Locale initialLocale = AppLocales.english,
  FakeLocalePreferenceStore? store,
}) {
  return EmiCalculatorApp(
    catalog: loadTestCatalog(),
    store: store ?? FakeLocalePreferenceStore(),
    initialLocale: initialLocale,
  );
}
