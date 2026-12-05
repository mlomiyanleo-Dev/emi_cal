import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('groupIntegerDigits', () {
    test('groups in the Indian lakh and crore system', () {
      expect(groupIntegerDigits('1000000'), '10,00,000');
      expect(groupIntegerDigits('10000000'), '1,00,00,000');
      expect(groupIntegerDigits('12345'), '12,345');
    });

    test('leaves short numbers untouched', () {
      expect(groupIntegerDigits(''), '');
      expect(groupIntegerDigits('7'), '7');
      expect(groupIntegerDigits('999'), '999');
    });
  });

  group('parseNumber', () {
    test('ignores grouping separators and surrounding spaces', () {
      expect(parseNumber('10,00,000'), 1000000);
      expect(parseNumber(' 8.5 '), 8.5);
    });

    test('returns null for blank, malformed, or non-finite input', () {
      expect(parseNumber(''), isNull);
      expect(parseNumber('   '), isNull);
      expect(parseNumber('abc'), isNull);
      expect(parseNumber('NaN'), isNull);
      expect(parseNumber('Infinity'), isNull);
    });
  });

  group('formatRupees', () {
    test('rounds to whole rupees by default', () {
      expect(formatRupees(1245501.31), '₹12,45,501');
    });

    test('keeps requested fraction digits', () {
      expect(formatRupees(20758.356, fractionDigits: 2), '₹20,758.36');
    });

    test('formats negative amounts with the sign in front of the symbol', () {
      expect(formatRupees(-2500, fractionDigits: 0), '-₹2,500');
    });
  });

  group('formatInputNumber', () {
    test('drops trailing zeros and decimal points', () {
      expect(formatInputNumber(9), '9');
      expect(formatInputNumber(8.5), '8.5');
      expect(formatInputNumber(1.0833333333), '1.083333');
    });
  });

  group('formatRupees at supported limits', () {
    test('formats the maximum supported amount with Indian grouping', () {
      expect(formatRupees(1e12), '₹10,00,00,00,00,000');
    });

    test('formats amounts below one rupee without a negative sign', () {
      expect(formatRupees(0.4), '₹0');
      expect(formatRupees(0.5, fractionDigits: 2), '₹0.50');
    });
  });
}
