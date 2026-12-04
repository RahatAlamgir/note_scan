import 'text_levels.dart';

/// The text drawn for a bullet character. Symbol fonts (Wingdings, Symbol) are
/// not available, so their usual characters are swapped for look-alikes.
String bulletGlyph(String ch, String? font) {
  final f = (font ?? '').toLowerCase();
  if (f.contains('wingdings')) {
    return switch (ch) {
      '§' => '▪',
      'Ø' => '➢',
      'ü' => '✓',
      'l' => '●',
      'n' => '■',
      'q' => '❑',
      'v' => '❖',
      'ž' => '○',
      'o' => '□',
      'u' => '◆',
      'è' => '➔',
      _ => '•',
    };
  }
  if (f.contains('symbol')) {
    return switch (ch) {
      '·' => '•',
      '§' => '▪',
      _ => '•',
    };
  }
  return ch;
}

/// "1." / "a)" / "IV." for [n] (1-based) in the numbering [type] of `a:buAutoNum`.
String autoNumLabel(String type, int n) {
  final String body;
  if (type.startsWith('alphaLc')) {
    body = _alpha(n).toLowerCase();
  } else if (type.startsWith('alphaUc')) {
    body = _alpha(n);
  } else if (type.startsWith('romanLc')) {
    body = _roman(n).toLowerCase();
  } else if (type.startsWith('romanUc')) {
    body = _roman(n);
  } else {
    body = '$n';
  }
  if (type.endsWith('ParenBoth')) return '($body)';
  if (type.endsWith('ParenR')) return '$body)';
  if (type.endsWith('Plain')) return body;
  return '$body.';
}

String _alpha(int n) {
  var v = n;
  final sb = StringBuffer();
  while (v > 0) {
    v--;
    sb.write(String.fromCharCode(65 + v % 26));
    v ~/= 26;
  }
  return sb.toString().split('').reversed.join();
}

String _roman(int n) {
  const map = [
    (1000, 'M'),
    (900, 'CM'),
    (500, 'D'),
    (400, 'CD'),
    (100, 'C'),
    (90, 'XC'),
    (50, 'L'),
    (40, 'XL'),
    (10, 'X'),
    (9, 'IX'),
    (5, 'V'),
    (4, 'IV'),
    (1, 'I'),
  ];
  var v = n;
  final sb = StringBuffer();
  for (final (value, s) in map) {
    while (v >= value) {
      sb.write(s);
      v -= value;
    }
  }
  return sb.toString();
}

/// Counts list numbers across the paragraphs of one text body.
class NumberCounter {
  final Map<int, int> _count = {};

  /// Next number at [level] for a list that starts at [startAt].
  int next(int level, int startAt) {
    _count.removeWhere((k, _) => k > level);
    final n = (_count[level] ?? (startAt - 1)) + 1;
    _count[level] = n;
    return n;
  }

  /// A paragraph that is not numbered ends the list at its level and deeper.
  void reset(int level) => _count.removeWhere((k, _) => k >= level);
}

/// True when [b] marks a numbered list.
bool isNumbered(BulletSpec? b) => b != null && !b.none && b.autoNum != null;
