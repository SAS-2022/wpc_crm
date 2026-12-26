import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/ltr_phone.dart';

/// Where character [i] of [text] is drawn in a right-to-left line.
double _x(String text, int i) {
  final p = TextPainter(text: TextSpan(text: text), textDirection: TextDirection.rtl)..layout();
  return p.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1)).first.left;
}

void main() {
  test('the + stays left of the digits in an Arabic line', () {
    for (final before in ['', 'BASEM · ', 'زوايا · ']) {
      for (final phone in ['+966551471021', '+966 55 147 1021']) {
        final t = '$before${ltrPhone(phone)}';
        final plus = t.indexOf('+');
        expect(_x(t, plus), lessThan(_x(t, plus + 1)), reason: t);
        expect(_x(t, plus + 1), lessThan(_x(t, t.length - 2)), reason: t);
      }
    }
    expect(_x('+966551471021', 0), greaterThan(_x('+966551471021', 1)), reason: 'the problem without it');
    expect(ltrPhone(''), '');
  });
}
