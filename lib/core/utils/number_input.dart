import 'package:flutter/services.dart';

class AppNumberFormatter extends TextInputFormatter {
  const AppNumberFormatter({this.allowDecimal = false});

  final bool allowDecimal;

  static const String _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  static const String _extendedArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
  static const String _decimalMarks = '.,٫';

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = _clean(newValue.text);
    if (text == newValue.text) {
      return newValue;
    }

    final int rawCursor = newValue.selection.baseOffset;
    final int safeCursor = rawCursor < 0 || rawCursor > newValue.text.length
        ? newValue.text.length
        : rawCursor;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: _clean(newValue.text.substring(0, safeCursor)).length,
      ),
    );
  }

  String _clean(String value) {
    final StringBuffer buffer = StringBuffer();
    bool hasDecimal = false;

    for (final int rune in value.runes) {
      final String char = String.fromCharCode(rune);
      final String? digit = _digit(char);
      if (digit != null) {
        buffer.write(digit);
        continue;
      }
      if (allowDecimal && !hasDecimal && _decimalMarks.contains(char)) {
        buffer.write('.');
        hasDecimal = true;
      }
    }

    return buffer.toString();
  }

  String? _digit(String char) {
    final int arabic = _arabicIndic.indexOf(char);
    if (arabic >= 0) {
      return '$arabic';
    }
    final int extended = _extendedArabicIndic.indexOf(char);
    if (extended >= 0) {
      return '$extended';
    }
    final int code = char.codeUnitAt(0);
    if (code >= 0x30 && code <= 0x39) {
      return char;
    }
    return null;
  }
}
