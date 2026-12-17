import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/latin_digits.dart';

void main() {
  test('Arabic and Persian digits become 0–9, Arabic separators too', () {
    expect(latinDigits('٢٤'), '24');
    expect(latinDigits('۱۲۵'), '125');
    expect(latinDigits('١٢٫٥'), '12.5');
    expect(latinDigits('١٬٢٠٠'), '1200');
    expect(latinDigits('12.5'), '12.5');
  });

  test('formatter rewrites while typing and keeps the cursor', () {
    TextEditingValue type(String old, String now) => const LatinDigitsFormatter().formatEditUpdate(
        TextEditingValue(text: old, selection: TextSelection.collapsed(offset: old.length)),
        TextEditingValue(text: now, selection: TextSelection.collapsed(offset: now.length)));
    final v = type('2', '2٤');
    expect(v.text, '24');
    expect(v.selection.baseOffset, 2);
    expect(numberInputFormatters.fold<TextEditingValue>(const TextEditingValue(text: '٢٤٫٥a', selection: TextSelection.collapsed(offset: 5)),
        (v, f) => f.formatEditUpdate(const TextEditingValue(), v)).text, '24.5');
  });
}
