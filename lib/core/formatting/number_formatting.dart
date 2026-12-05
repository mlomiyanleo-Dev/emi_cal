import 'dart:math';

/// Parses user-entered numbers such as `10,00,000` or `8.5`.
/// Returns null for blank, malformed, or non-finite input.
double? parseNumber(String text) {
  final cleaned = text.replaceAll(',', '').trim();
  if (cleaned.isEmpty) return null;
  final value = double.tryParse(cleaned);
  return value != null && value.isFinite ? value : null;
}

/// Groups a string of integer digits in the Indian numbering system,
/// e.g. `1000000` becomes `10,00,000`.
String groupIntegerDigits(String digits) {
  if (digits.length <= 3) return digits;
  final lastGroup = digits.substring(digits.length - 3);
  final head = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  for (var end = head.length; end > 0; end -= 2) {
    groups.insert(0, head.substring(max(0, end - 2), end));
  }
  return '${groups.join(',')},$lastGroup';
}

/// Formats an amount as rupees with Indian digit grouping, e.g. `₹20,758.36`.
String formatRupees(double amount, {int fractionDigits = 0}) {
  final fixed = amount.toStringAsFixed(fractionDigits);
  final isNegative = fixed.startsWith('-');
  final unsigned = isNegative ? fixed.substring(1) : fixed;
  final parts = unsigned.split('.');
  final fraction = parts.length == 2 ? '.${parts[1]}' : '';
  return '${isNegative ? '-' : ''}₹${groupIntegerDigits(parts[0])}$fraction';
}

/// Formats a number for an input field without trailing zeros, e.g. `8.5` or `9`.
String formatInputNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(6).replaceFirst(RegExp(r'0+$'), '');
}
