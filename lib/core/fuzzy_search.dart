// Loose word-by-word search for pickers (2026-12-16, user: "002 snk 18" must
// find "SW 002 Senkron 18mm"). Every typed word has to match a word of the
// text, in any order:
//   exact word ("002" = 002)            best
//   start of a word ("18" → 18mm, "senk" → Senkron)
//   inside a word ("kron" → Senkron)
//   letters in order from the word's first letter ("snk" → Senkron)
// Letters and digits are separate words on both sides ("18mm" = 18 + mm,
// "280*210*18" = 280, 210, 18). Folded with [foldSearch] rules (case, Arabic
// letter forms, Arabic digits). Gives the matched characters to highlight.

import 'search_text.dart';

class FuzzyHit {
  const FuzzyHit(this.score, this.ranges);

  /// Higher = better match.
  final double score;

  /// [start, end) character ranges of the ORIGINAL text, sorted, merged.
  final List<(int, int)> ranges;
}

/// One word of the folded text: its folded characters and, for each, the
/// index in the original text.
class _Word {
  _Word(this.text, this.at);
  final String text;
  final List<int> at;
}

bool _isDigit(int c) => c >= 0x30 && c <= 0x39;
bool _isWordChar(int c) => _isDigit(c) || (c >= 0x61 && c <= 0x7A) || c >= 0x80;

/// Splits folded text into words: runs of letters or of digits.
List<_Word> _words(String folded, List<int> at) {
  final out = <_Word>[];
  final buf = StringBuffer();
  var idx = <int>[];
  bool? digits;
  void flush() {
    if (buf.isNotEmpty) out.add(_Word(buf.toString(), idx));
    buf.clear();
    idx = <int>[];
    digits = null;
  }

  for (var i = 0; i < folded.length; i++) {
    final c = folded.codeUnitAt(i);
    if (!_isWordChar(c)) {
      flush();
      continue;
    }
    final d = _isDigit(c);
    if (digits != null && digits != d) flush();
    digits = d;
    buf.writeCharCode(c);
    idx.add(at[i]);
  }
  flush();
  return out;
}

/// The typed words, split the same way ("18mm" → 18, mm).
List<String> fuzzyQueryWords(String query) {
  final (f, at) = foldSearchMapped(query);
  return [for (final w in _words(f, at)) w.text];
}

/// How [q] matches [w]: score + matched positions in [w], or null.
(double, List<int>)? _match(String q, String w) {
  if (w == q) return (100, [for (var i = 0; i < q.length; i++) i]);
  if (w.startsWith(q)) return (80, [for (var i = 0; i < q.length; i++) i]);
  final inside = q.length >= 2 ? w.indexOf(q) : -1;
  if (inside >= 0) return (50, [for (var i = 0; i < q.length; i++) inside + i]);
  // Letters in order, starting at the word's first letter (not for numbers:
  // "18" must not find 1x8).
  if (q.length >= 2 && !_isDigit(q.codeUnitAt(0)) && w.codeUnitAt(0) == q.codeUnitAt(0)) {
    final pos = <int>[0];
    var j = 1;
    for (var i = 1; i < w.length && j < q.length; i++) {
      if (w.codeUnitAt(i) == q.codeUnitAt(j)) {
        pos.add(i);
        j++;
      }
    }
    if (j == q.length) {
      // Fewer skipped letters = better.
      final spread = pos.last - pos.first + 1 - q.length;
      return (30 - spread.clamp(0, 20).toDouble(), pos);
    }
  }
  return null;
}

/// Does every word of [query] match [text]? null when not, or when [query]
/// has no words. [highlightUpTo]: only ranges before this index are returned
/// (the visible part when extra searchable text is appended).
FuzzyHit? fuzzyMatch(String text, String query, {int? highlightUpTo}) {
  final qs = fuzzyQueryWords(query);
  if (qs.isEmpty) return null;
  final (f, at) = foldSearchMapped(text);
  final words = _words(f, at);
  final used = <int>{};
  final chars = <int>{};
  var score = 0.0;
  for (final q in qs) {
    (double, List<int>, int)? best;
    for (var wi = 0; wi < words.length; wi++) {
      final m = _match(q, words[wi].text);
      if (m == null) continue;
      // A word already taken by another typed word counts a little less.
      final s = used.contains(wi) ? m.$1 - 25 : m.$1;
      if (best == null || s > best.$1) best = (s, m.$2, wi);
    }
    if (best == null) return null;
    score += best.$1;
    used.add(best.$3);
    for (final p in best.$2) {
      chars.add(words[best.$3].at[p]);
    }
  }
  final limit = highlightUpTo ?? text.length;
  final sorted = chars.where((c) => c < limit).toList()..sort();
  final ranges = <(int, int)>[];
  for (final c in sorted) {
    if (ranges.isNotEmpty && ranges.last.$2 == c) {
      ranges[ranges.length - 1] = (ranges.last.$1, c + 1);
    } else {
      ranges.add((c, c + 1));
    }
  }
  // Shorter texts first among equal matches.
  return FuzzyHit(score - text.length / 1000, ranges);
}

/// [items] matching [query], best first, at most [limit]. [textOf] = the
/// searchable text; [shownLength] = how much of it is shown (highlights).
List<(T, FuzzyHit)> fuzzySearch<T>(
  Iterable<T> items,
  String query,
  String Function(T) textOf, {
  int Function(T)? shownLength,
  int limit = 40,
}) {
  final hits = <(T, FuzzyHit)>[];
  for (final x in items) {
    final h = fuzzyMatch(textOf(x), query, highlightUpTo: shownLength?.call(x));
    if (h != null) hits.add((x, h));
  }
  hits.sort((a, b) => b.$2.score.compareTo(a.$2.score));
  return hits.take(limit).toList();
}
