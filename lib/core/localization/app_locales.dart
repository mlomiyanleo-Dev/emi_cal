import 'package:flutter/widgets.dart';

/// The languages the app supports. English is the default.
abstract final class AppLocales {
  static const english = Locale('en');
  static const hindi = Locale('hi');

  static const all = [english, hindi];

  static const fallback = english;

  static bool isSupported(Locale locale) =>
      fromLanguageCode(locale.languageCode) != null;

  static Locale? fromLanguageCode(String? languageCode) {
    for (final locale in all) {
      if (locale.languageCode == languageCode) return locale;
    }
    return null;
  }

  /// Names are shown in their own language so users can find theirs.
  static String nativeName(Locale locale) => switch (locale.languageCode) {
    'hi' => 'हिन्दी (Hindi)',
    _ => 'English',
  };
}
