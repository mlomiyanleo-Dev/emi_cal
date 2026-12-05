import 'package:bloc_test/bloc_test.dart';
import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:emi_cal/core/localization/locale_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_app.dart';

void main() {
  group('LocaleCubit', () {
    blocTest<LocaleCubit, Locale>(
      'switching to Hindi emits Hindi and saves the choice',
      build: () {
        return LocaleCubit(
          store: FakeLocalePreferenceStore(),
          initial: AppLocales.english,
        );
      },
      act: (cubit) => cubit.select(AppLocales.hindi),
      expect: () => [AppLocales.hindi],
      verify: (cubit) {
        final store = cubit.store as FakeLocalePreferenceStore;
        expect(store.writes, ['hi']);
      },
    );

    blocTest<LocaleCubit, Locale>(
      'selecting the current language does nothing',
      build: () => LocaleCubit(
        store: FakeLocalePreferenceStore(),
        initial: AppLocales.english,
      ),
      act: (cubit) => cubit.select(AppLocales.english),
      expect: () => <Locale>[],
      verify: (cubit) {
        final store = cubit.store as FakeLocalePreferenceStore;
        expect(store.writes, isEmpty);
      },
    );

    blocTest<LocaleCubit, Locale>(
      'an unsupported language is ignored',
      build: () => LocaleCubit(
        store: FakeLocalePreferenceStore(),
        initial: AppLocales.english,
      ),
      act: (cubit) => cubit.select(const Locale('fr')),
      expect: () => <Locale>[],
    );
  });

  group('restoreLocale', () {
    test('defaults to English on first launch', () {
      expect(restoreLocale(FakeLocalePreferenceStore()), AppLocales.english);
    });

    test('restores a saved Hindi choice', () {
      expect(restoreLocale(FakeLocalePreferenceStore('hi')), AppLocales.hindi);
    });

    test('ignores a saved value that is no longer supported', () {
      expect(
        restoreLocale(FakeLocalePreferenceStore('xx')),
        AppLocales.english,
      );
    });
  });
}
