import 'package:flutter/services.dart';

/// Arabic-Indic (٠–٩) and Persian (۰–۹) digits → 0–9, Arabic decimal
/// separator ٫ → '.', Arabic comma ، → ','; thousands separator ٬ dropped.
String latinDigits(String s) {
  final b = StringBuffer();
  for (final c in s.runes) {
    if (c >= 0x660 && c <= 0x669) {
      b.writeCharCode(0x30 + c - 0x660);
    } else if (c >= 0x6F0 && c <= 0x6F9) {
      b.writeCharCode(0x30 + c - 0x6F0);
    } else if (c == 0x66B) {
      b.write('.');
    } else if (c == 0x60C) {
      b.write(',');
    } else if (c != 0x66C) {
      b.writeCharCode(c);
    }
  }
  return b.toString();
}

/// Rewrites Arabic digits as they are typed or pasted (٢٤ → 24), keeping
/// the cursor where it was.
class LatinDigitsFormatter extends TextInputFormatter {
  const LatinDigitsFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = latinDigits(newValue.text);
    if (text == newValue.text) return newValue;
    int at(int offset) => offset < 0 ? offset : latinDigits(newValue.text.substring(0, offset.clamp(0, newValue.text.length))).length;
    return newValue.copyWith(
      text: text,
      selection: newValue.selection.copyWith(baseOffset: at(newValue.selection.baseOffset), extentOffset: at(newValue.selection.extentOffset)),
      composing: TextRange.empty,
    );
  }
}

/// Number boxes (quantity, price, discount): Arabic digits become 0–9,
/// anything but digits and a separator is refused.
final numberInputFormatters = <TextInputFormatter>[
  const LatinDigitsFormatter(),
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
];
