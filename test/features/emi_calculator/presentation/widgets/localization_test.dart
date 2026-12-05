import 'package:emi_cal/core/localization/app_locales.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/test_app.dart';

Future<void> _pumpAt(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  double textScale = 1,
  Locale locale = AppLocales.english,
  FakeLocalePreferenceStore? store,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(testApp(initialLocale: locale, store: store));
  await tester.pumpAndSettle();
}

Future<void> _chooseHindi(WidgetTester tester) async {
  await tester.tap(find.byType(PopupMenuButton<Locale>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('हिन्दी (Hindi)'));
  await tester.pumpAndSettle();
}

Future<void> _enterLoan(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '1000000');
  await tester.enterText(find.byType(TextField).at(1), '9');
  await tester.enterText(find.byType(TextField).at(2), '5');
}

void main() {
  testWidgets('English is the initial language', (tester) async {
    await _pumpAt(tester);

    expect(find.text('Calculate EMI'), findsOneWidget);
    expect(find.text('Loan Details'), findsOneWidget);
  });

  testWidgets('choosing Hindi translates the whole page immediately', (
    tester,
  ) async {
    final store = FakeLocalePreferenceStore();
    await _pumpAt(tester, store: store);

    await _chooseHindi(tester);

    expect(find.text('Calculate EMI'), findsNothing);
    expect(find.text('EMI की गणना करें'), findsOneWidget);
    expect(find.text('ऋण विवरण'), findsOneWidget);
    expect(find.text('होम ऋण'), findsOneWidget);
    expect(find.text('कुल भुगतान (मूलधन + ब्याज)'), findsNothing);
    expect(store.writes, ['hi']);
  });

  testWidgets('a saved Hindi choice is applied on the next launch', (
    tester,
  ) async {
    await _pumpAt(tester, locale: AppLocales.hindi);

    expect(find.text('EMI की गणना करें'), findsOneWidget);
    expect(find.text('Calculate EMI'), findsNothing);
  });

  testWidgets('entered values survive a language switch', (tester) async {
    await _pumpAt(tester);
    await _enterLoan(tester);

    await _chooseHindi(tester);

    expect(find.text('10,00,000'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('Hindi calculation gives the same figures as English', (
    tester,
  ) async {
    await _pumpAt(tester, locale: AppLocales.hindi);
    await _enterLoan(tester);
    final button = find.text('EMI की गणना करें');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('भुगतान सारांश'), findsOneWidget);
    expect(find.text('₹20,758.36'), findsOneWidget);
    expect(find.text('₹12,45,501'), findsWidgets);
  });

  testWidgets('Hindi validation messages appear for an empty form', (
    tester,
  ) async {
    await _pumpAt(tester, locale: AppLocales.hindi);
    final button = find.text('EMI की गणना करें');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('ऋण राशि दर्ज करें'), findsOneWidget);
    expect(find.text('ब्याज दर दर्ज करें'), findsOneWidget);
    expect(find.text('ऋण अवधि दर्ज करें'), findsOneWidget);
  });

  for (final viewport in const [
    Size(320, 640),
    Size(768, 1024),
    Size(1440, 900),
  ]) {
    testWidgets(
      'Hindi text with 1.5x scale does not overflow at ${viewport.width.toInt()}px',
      (tester) async {
        await _pumpAt(
          tester,
          size: viewport,
          textScale: 1.5,
          locale: AppLocales.hindi,
        );
        await _enterLoan(tester);
        final button = find.text('EMI की गणना करें');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();

        // Overflow is reported as a test failure, so reaching this point
        // with the summary visible means the layout held.
        expect(find.text('भुगतान सारांश'), findsOneWidget);
      },
    );
  }
}
