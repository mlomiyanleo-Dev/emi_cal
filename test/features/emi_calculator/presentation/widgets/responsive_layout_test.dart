import 'package:emi_cal/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Viewports from the responsive audit brief, in portrait orientation.
const _viewports = <String, Size>{
  'small mobile 320x640': Size(320, 640),
  'standard mobile 360x800': Size(360, 800),
  'large mobile 390x844': Size(390, 844),
  'large phone 430x932': Size(430, 932),
  'small tablet 600x960': Size(600, 960),
  'tablet 768x1024': Size(768, 1024),
  'laptop 1280x800': Size(1280, 800),
  'desktop 1440x900': Size(1440, 900),
  'large desktop 1920x1080': Size(1920, 1080),
  'ultra-wide 2560x1440': Size(2560, 1440),
};

Future<void> _pumpApp(
  WidgetTester tester,
  Size size, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(const EmiCalculatorApp());
  await tester.pumpAndSettle();
}

Future<void> _enterAndCalculate(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '1000000');
  await tester.enterText(find.byType(TextField).at(1), '9');
  await tester.enterText(find.byType(TextField).at(2), '5');
  final button = find.text('Calculate EMI');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  _registerDialogTests();

  for (final entry in _viewports.entries) {
    for (final landscape in [false, true]) {
      final size = landscape
          ? Size(entry.value.height, entry.value.width)
          : entry.value;
      final orientation = landscape ? 'landscape' : 'portrait';

      testWidgets(
        '${entry.key} $orientation: empty form renders without errors',
        (tester) async {
          await _pumpApp(tester, size);
          expect(find.text('Calculate EMI'), findsOneWidget);
        },
      );

      testWidgets('${entry.key} $orientation: result renders without errors', (
        tester,
      ) async {
        await _pumpApp(tester, size);
        await _enterAndCalculate(tester);
        expect(find.text('Repayment Summary'), findsOneWidget);
      });
    }
  }

  for (final scale in [1.25, 1.5]) {
    for (final size in [const Size(360, 800), const Size(1280, 800)]) {
      testWidgets(
        'text scale $scale at ${size.width.toInt()}x${size.height.toInt()}: result renders',
        (tester) async {
          await _pumpApp(tester, size, textScale: scale);
          await _enterAndCalculate(tester);
          expect(find.text('Repayment Summary'), findsOneWidget);
        },
      );
    }
  }
}

void _registerDialogTests() {
  for (final scale in [1.0, 1.5]) {
    testWidgets('info dialogs fit a 320x640 screen at text scale $scale', (
      tester,
    ) async {
      await _pumpApp(tester, const Size(320, 640), textScale: scale);
      await _enterAndCalculate(tester);

      await tester.ensureVisible(find.text('How EMI Works').first);
      await tester.tap(find.text('How EMI Works').first);
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsOneWidget);
      await tester.ensureVisible(find.text('Close'));
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Amortization').first);
      await tester.tap(find.text('Amortization').first);
      await tester.pumpAndSettle();
      expect(find.text('Month'), findsOneWidget);
    });
  }
}
