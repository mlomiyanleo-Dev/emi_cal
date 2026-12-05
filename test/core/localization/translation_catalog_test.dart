import 'package:flutter/widgets.dart';
import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/translation_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_app.dart';

final _placeholder = RegExp(r'\{(\w+)\}');

Set<String> _placeholdersIn(String text) => {
  for (final match in _placeholder.allMatches(text)) match.group(1)!,
};

void main() {
  final catalog = loadTestCatalog();

  group('translation files', () {
    test(
      'both files are bundled assets, loadable through rootBundle',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final bundled = await TranslationCatalog.loadFromBundle(rootBundle);
        expect(bundled.english, catalog.english);
        expect(bundled.hindi, catalog.hindi);
      },
    );

    test('Hindi has exactly the same keys as English', () {
      expect(catalog.hindi.keys.toSet(), catalog.english.keys.toSet());
    });

    test('no Hindi value is empty or identical to its English source', () {
      for (final key in catalog.english.keys) {
        final hindi = catalog.hindi[key]!;
        expect(hindi.trim(), isNotEmpty, reason: 'empty Hindi for $key');
        // Only the brand-like "EMI" and pure numbers/symbols may repeat.
        if (!RegExp(r'^[\d\s₹%.,()\-–:+/]*$').hasMatch(hindi)) {
          expect(
            hindi,
            isNot(catalog.english[key]),
            reason: 'Hindi for $key is still English',
          );
        }
      }
    });

    test('each key uses the same placeholders in both languages', () {
      for (final key in catalog.english.keys) {
        expect(
          _placeholdersIn(catalog.hindi[key]!),
          _placeholdersIn(catalog.english[key]!),
          reason: 'placeholder mismatch for $key',
        );
      }
    });

    test('no translation contains a stray brace or unfilled template', () {
      for (final text in [...catalog.english.values, ...catalog.hindi.values]) {
        expect(text.contains('{'), _placeholder.hasMatch(text), reason: text);
      }
    });
  });

  group('AppStrings', () {
    test('returns the text for the active language', () {
      expect(
        catalog.forLocale(AppLocales.english).t('actions.calculate'),
        'Calculate EMI',
      );
      expect(
        catalog.forLocale(AppLocales.hindi).t('actions.calculate'),
        'EMI की गणना करें',
      );
    });

    test('replaces placeholders with the supplied arguments', () {
      expect(
        catalog.forLocale(AppLocales.english).t('validation.rate_too_high', {
          'limit': '100',
        }),
        'Interest rate cannot exceed 100%',
      );
    });

    test('falls back to English when the Hindi key is missing', () {
      final partial = TranslationCatalog(
        english: {'only.english': 'English text'},
        hindi: const {},
      );
      expect(
        partial.forLocale(AppLocales.hindi).t('only.english'),
        'English text',
      );
    });

    test('returns the key itself when no language has it', () {
      expect(
        catalog.forLocale(AppLocales.hindi).t('does.not.exist'),
        'does.not.exist',
      );
    });

    test('unsupported language codes use English', () {
      final strings = catalog.forLocale(const Locale('fr'));
      expect(strings.t('actions.reset'), 'Reset');
    });
  });

  group('flattenTranslations', () {
    test('turns nested objects into dotted keys', () {
      expect(
        flattenTranslations({
          'a': {
            'b': {'c': 'deep'},
            'd': 'shallow',
          },
        }),
        {'a.b.c': 'deep', 'a.d': 'shallow'},
      );
    });

    test('rejects a file whose root is not an object', () {
      expect(
        () => flattenTranslations(['not', 'an', 'object']),
        throwsFormatException,
      );
    });
  });

  group('AppLocales', () {
    test('English is the default and Hindi is supported', () {
      expect(AppLocales.fallback, AppLocales.english);
      expect(AppLocales.isSupported(const Locale('hi')), isTrue);
      expect(AppLocales.isSupported(const Locale('fr')), isFalse);
    });

    test('names each language in its own script', () {
      expect(AppLocales.nativeName(AppLocales.english), 'English');
      expect(AppLocales.nativeName(AppLocales.hindi), 'हिन्दी (Hindi)');
    });
  });
}
