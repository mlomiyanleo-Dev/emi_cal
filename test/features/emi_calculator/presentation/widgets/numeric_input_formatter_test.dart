import 'package:emi_cal/features/emi_calculator/presentation/widgets/numeric_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TextEditingValue _typed(String text, {int? caret}) {
  return TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: caret ?? text.length),
  );
}

void main() {
  const amountFormatter = NumericInputFormatter(groupThousands: true);
  const plainFormatter = NumericInputFormatter();

  group('NumericInputFormatter', () {
    test('groups the amount in the Indian style as the user types', () {
      final result = amountFormatter.formatEditUpdate(
        const TextEditingValue(),
        _typed('1000000'),
      );

      expect(result.text, '10,00,000');
      expect(result.selection.baseOffset, 9);
    });

    test('keeps the decimal part ungrouped', () {
      final result = amountFormatter.formatEditUpdate(
        const TextEditingValue(),
        _typed('12345.5'),
      );

      expect(result.text, '12,345.5');
    });

    test('rejects letters and a second decimal point', () {
      const old = TextEditingValue(text: '12');

      expect(amountFormatter.formatEditUpdate(old, _typed('12a')), old);
      expect(amountFormatter.formatEditUpdate(old, _typed('-5')), old);
      expect(plainFormatter.formatEditUpdate(old, _typed('12,5')), old);
      expect(plainFormatter.formatEditUpdate(old, _typed('1.2.3')), old);
    });

    test('keeps the caret at the same digit when a digit is deleted and the number regroups', () {
      final result = amountFormatter.formatEditUpdate(
        const TextEditingValue(text: '10,00,000'),
        _typed('10,0,000', caret: 4),
      );

      expect(result.text, '1,00,000');
      expect(result.selection.baseOffset, 4);
    });

    test('does not add grouping to the plain numeric field', () {
      final result = plainFormatter.formatEditUpdate(
        const TextEditingValue(),
        _typed('1000000'),
      );

      expect(result.text, '1000000');
    });
  });
}
