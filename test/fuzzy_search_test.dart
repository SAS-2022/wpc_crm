import 'package:flutter_test/flutter_test.dart';
import 'package:wpc_crm/core/fuzzy_search.dart';

void main() {
  String marked(String text, FuzzyHit h) {
    final b = StringBuffer();
    var at = 0;
    for (final (s, e) in h.ranges) {
      b
        ..write(text.substring(at, s))
        ..write('[')
        ..write(text.substring(s, e))
        ..write(']');
      at = e;
    }
    return (b..write(text.substring(at))).toString();
  }

  test('"002 snk 18" finds SW 002 Senkron 18mm, any order', () {
    const t = 'SW 002 Senkron 280*210*18mm';
    final h = fuzzyMatch(t, '002 snk 18')!;
    expect(marked(t, h), 'SW [002] [S]e[nk]ron 280*210*[18]mm');
    expect(fuzzyMatch(t, '18 senkron sw'), isNotNull);
    expect(fuzzyMatch(t, '003 snk'), isNull);
    expect(fuzzyMatch(t, 'xnk'), isNull); // must start at the word's first letter
  });

  test('numbers match whole or start of a number, never scattered digits', () {
    expect(fuzzyMatch('Board 1x8', '18'), isNull);
    expect(fuzzyMatch('Edge 0.6*22', '22'), isNotNull);
    expect(fuzzyMatch('Panel 180mm', '18'), isNotNull);
  });

  test('exact words rank above starts, starts above scattered letters', () {
    final hits = fuzzySearch(
      ['SW 018 Snow', 'SW 002 Senkron 18mm', 'SW 002 Sink 18mm'],
      'sink 18',
      (s) => s,
    );
    expect(hits.first.$1, 'SW 002 Sink 18mm');
    expect(hits.map((h) => h.$1), isNot(contains('SW 018 Snow')));
  });

  test('Arabic folded; highlight limited to the shown part', () {
    expect(fuzzyMatch('لوح أبيض', 'ابيض'), isNotNull);
    const shown = 'SW 002 Senkron';
    final h = fuzzyMatch('$shown | REF9 139 beige', 'senk beige', highlightUpTo: shown.length)!;
    expect(h.ranges, [(7, 11)]);
  });
}
