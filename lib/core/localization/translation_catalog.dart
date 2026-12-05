import 'dart:convert';

import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:flutter/widgets.dart';

/// Flat translation table: nested JSON keys become dotted keys such as
/// `validation.amount_required`.
typedef TranslationMap = Map<String, String>;

/// Both translation files, parsed once. English is the fallback for every
/// other language, so a missing Hindi key still shows English text.
class TranslationCatalog {
  const TranslationCatalog({required this.english, required this.hindi});

  static const englishAsset = 'assets/translations/en.json';
  static const hindiAsset = 'assets/translations/hi.json';

  final TranslationMap english;
  final TranslationMap hindi;

  /// Throws [FormatException] if a translation file is malformed. This runs
  /// once at startup, so a broken asset fails fast instead of showing keys.
  factory TranslationCatalog.fromJson({
    required String english,
    required String hindi,
  }) {
    return TranslationCatalog(
      english: flattenTranslations(jsonDecode(english)),
      hindi: flattenTranslations(jsonDecode(hindi)),
    );
  }

  static Future<TranslationCatalog> loadFromBundle(AssetBundle bundle) async {
    return TranslationCatalog.fromJson(
      english: await bundle.loadString(englishAsset),
      hindi: await bundle.loadString(hindiAsset),
    );
  }

  AppStrings forLocale(Locale locale) {
    final values = locale.languageCode == AppLocales.hindi.languageCode
        ? hindi
        : english;
    return AppStrings(locale: locale, values: values, fallback: english);
  }
}

TranslationMap flattenTranslations(Object? json, [String prefix = '']) {
  if (json is! Map<String, dynamic>) {
    throw FormatException('Translations must be a JSON object at "$prefix".');
  }
  final result = <String, String>{};
  json.forEach((key, value) {
    final path = prefix.isEmpty ? key : '$prefix.$key';
    if (value is String) {
      result[path] = value;
    } else {
      result.addAll(flattenTranslations(value, path));
    }
  });
  return result;
}
