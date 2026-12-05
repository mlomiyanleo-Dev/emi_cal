import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:flutter/services.dart';

/// Accepts digits with an optional decimal point. When [groupThousands] is set,
/// the integer part is grouped in the Indian style while the user types.
class NumericInputFormatter extends TextInputFormatter {
  const NumericInputFormatter({this.groupThousands = false});

  static final _numberPattern = RegExp(r'^\d*\.?\d*$');

  final bool groupThousands;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final stripped = groupThousands
        ? newValue.text.replaceAll(',', '')
        : newValue.text;
    if (!_numberPattern.hasMatch(stripped)) return oldValue;

    final formatted = groupThousands ? _groupAmount(stripped) : stripped;
    final caret = _caretAfterDigits(
      formatted,
      _significantCharsBeforeCaret(newValue),
    );
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: caret),
    );
  }

  String _groupAmount(String text) {
    final dot = text.indexOf('.');
    final integer = dot == -1 ? text : text.substring(0, dot);
    final fraction = dot == -1 ? '' : text.substring(dot);
    return '${groupIntegerDigits(integer)}$fraction';
  }

  int _significantCharsBeforeCaret(TextEditingValue value) {
    final caret = value.selection.isValid
        ? value.selection.extentOffset
        : value.text.length;
    final before = value.text.substring(0, caret.clamp(0, value.text.length));
    return groupThousands ? before.replaceAll(',', '').length : before.length;
  }

  int _caretAfterDigits(String formatted, int count) {
    var seen = 0;
    for (var index = 0; index < formatted.length; index++) {
      if (seen == count) return index;
      if (formatted[index] != ',') seen++;
    }
    return formatted.length;
  }
}
