import 'package:flutter/widgets.dart';

/// Translated text for one locale. Looks up keys in the active language,
/// then in English, and returns the key itself only if both are missing.
class AppStrings {
  const AppStrings({
    required this.locale,
    required this.values,
    required this.fallback,
  });

  final Locale locale;
  final Map<String, String> values;
  final Map<String, String> fallback;

  static final _placeholder = RegExp(r'\{(\w+)\}');

  /// Returns the text for [key], replacing `{name}` placeholders with [args].
  String t(String key, [Map<String, String> args = const {}]) {
    final template = values[key] ?? fallback[key] ?? key;
    if (args.isEmpty) return template;
    return template.replaceAllMapped(
      _placeholder,
      (match) => args[match.group(1)] ?? match.group(0)!,
    );
  }

  static AppStrings of(BuildContext context) {
    final strings = Localizations.of<AppStrings>(context, AppStrings);
    assert(
      strings != null,
      'AppStringsDelegate is missing from localizationsDelegates.',
    );
    return strings!;
  }
}

extension AppStringsContext on BuildContext {
  AppStrings get strings => AppStrings.of(this);
}
