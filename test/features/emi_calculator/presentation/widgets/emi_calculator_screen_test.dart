import 'package:emi_cal/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _mobile = Size(390, 844);
const _tablet = Size(768, 1024);
const _desktop = Size(1440, 900);

Future<void> _pumpAt(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const EmiCalculatorApp());
  await tester.pumpAndSettle();
}

Future<void> _calculate(WidgetTester tester) async {
  final button = find.text('Calculate EMI');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  for (final entry in {
    'mobile': _mobile,
    'tablet': _tablet,
    'desktop': _desktop,
  }.entries) {
    group('${entry.key} layout', () {
      testWidgets('lays out without overflow and calculates a loan', (
        tester,
      ) async {
        await _pumpAt(tester, entry.value);

        await tester.enterText(find.byType(TextField).at(0), '1000000');
        await tester.enterText(find.byType(TextField).at(1), '9');
        await tester.enterText(find.byType(TextField).at(2), '5');
        await _calculate(tester);

        expect(find.text('Repayment Summary'), findsOneWidget);
        expect(find.text('₹20,758.36'), findsOneWidget);
        expect(find.text('₹12,45,501'), findsWidgets);
      });

      testWidgets('shows validation messages for an empty form', (
        tester,
      ) async {
        await _pumpAt(tester, entry.value);

        await _calculate(tester);

        expect(find.text('Enter a loan amount'), findsOneWidget);
        expect(find.text('Enter an interest rate'), findsOneWidget);
        expect(find.text('Enter a loan tenure'), findsOneWidget);
        expect(find.text('Repayment Summary'), findsNothing);
      });
    });
  }

  testWidgets('reset clears inputs and the previous result', (tester) async {
    await _pumpAt(tester, _desktop);

    await tester.enterText(find.byType(TextField).at(0), '1000000');
    await tester.enterText(find.byType(TextField).at(1), '9');
    await tester.enterText(find.byType(TextField).at(2), '5');
    await _calculate(tester);
    expect(find.text('Repayment Summary'), findsOneWidget);

    await tester.ensureVisible(find.text('Reset'));
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Repayment Summary'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).controller?.text,
      '',
    );
  });

  testWidgets('info panels open from the header', (tester) async {
    await _pumpAt(tester, _desktop);

    await tester.tap(find.text('How EMI Works').first);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('An equated monthly instalment'),
      findsOneWidget,
    );
  });
}
