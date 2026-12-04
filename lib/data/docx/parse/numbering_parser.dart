import 'package:xml/xml.dart';

import '../model/para_props.dart';
import '../model/run_props.dart';
import 'prop_parsers.dart';
import 'xml_helpers.dart';

class _Level {
  _Level({required this.start, required this.fmt, required this.text, required this.pPr, required this.rPr, this.font});

  final int start;
  final String fmt, text;
  final ParaProps pPr;
  final RunProps rPr;
  final String? font;
}

/// A list label for one paragraph.
class ListLabel {
  const ListLabel(this.text, this.pPr, this.rPr);

  final String text;

  /// Indents of the list level.
  final ParaProps pPr;
  final RunProps rPr;
}

/// Reads numbering.xml and counts list items in document order.
class Numbering {
  Numbering._(this._abstract, this._nums);

  final Map<int, Map<int, _Level>> _abstract;
  final Map<int, int> _nums;
  final Map<int, List<int>> _counters = {};

  factory Numbering.parse(XmlDocument? doc, PropParsers props) {
    final abstract = <int, Map<int, _Level>>{};
    final nums = <int, int>{};
    if (doc != null) {
      for (final a in doc.rootElement.kids('abstractNum')) {
        final id = int.tryParse(a.attr('abstractNumId') ?? '');
        if (id == null) continue;
        final levels = <int, _Level>{};
        for (final l in a.kids('lvl')) {
          final ilvl = int.tryParse(l.attr('ilvl') ?? '');
          if (ilvl == null) continue;
          levels[ilvl] = _Level(
            start: int.tryParse(l.childAttr('start') ?? '') ?? 1,
            fmt: l.childAttr('numFmt') ?? 'decimal',
            text: l.childAttr('lvlText') ?? '',
            pPr: props.para(l.child('pPr')),
            rPr: props.run(l.child('rPr')),
            font: l.child('rPr')?.child('rFonts')?.attr('ascii'),
          );
        }
        abstract[id] = levels;
      }
      for (final n in doc.rootElement.kids('num')) {
        final id = int.tryParse(n.attr('numId') ?? '');
        final aid = int.tryParse(n.childAttr('abstractNumId') ?? '');
        if (id != null && aid != null) nums[id] = aid;
      }
    }
    return Numbering._(abstract, nums);
  }

  /// The label for the next list paragraph of [numId] at [level], or null.
  ListLabel? next(int? numId, int? level) {
    if (numId == null || numId == 0) return null;
    final aid = _nums[numId];
    final levels = aid == null ? null : _abstract[aid];
    final lvl = (levels == null) ? null : levels[level ?? 0];
    if (aid == null || lvl == null) return null;
    final ilvl = level ?? 0;
    final counters = _counters.putIfAbsent(aid, () => List<int>.filled(9, 0));
    if (counters[ilvl] == 0) {
      counters[ilvl] = lvl.start;
    } else {
      counters[ilvl]++;
    }
    for (var i = ilvl + 1; i < 9; i++) {
      counters[i] = 0;
    }
    return ListLabel(_format(levels!, lvl, counters, ilvl), lvl.pPr, lvl.rPr);
  }

  /// Level indents without counting (used to size the paragraph for a style-linked list).
  ParaProps? levelProps(int? numId, int? level) {
    final aid = _nums[numId];
    return aid == null ? null : _abstract[aid]?[level ?? 0]?.pPr;
  }

  String _format(Map<int, _Level> levels, _Level lvl, List<int> counters, int ilvl) {
    if (lvl.fmt == 'bullet') return _bullet(lvl.text, lvl.font);
    if (lvl.fmt == 'none') return '';
    var out = lvl.text;
    for (var i = 0; i < 9; i++) {
      final token = '%${i + 1}';
      if (!out.contains(token)) continue;
      final l = levels[i];
      final n = counters[i] == 0 ? (l?.start ?? 1) : counters[i];
      out = out.replaceAll(token, _number(n, l?.fmt ?? 'decimal'));
    }
    return out;
  }

  static String _bullet(String text, String? font) {
    if (text.isEmpty) return '•';
    final c = text.codeUnitAt(0);
    switch (c) {
      case 0xF0B7:
      case 0x00B7:
        return '•';
      case 0xF0A7:
        return '▪';
      case 0xF0D8:
        return '➢';
      case 0xF0FC:
        return '✓';
      case 0xF076:
        return '❖';
      case 0xF0A8:
        return '□';
    }
    if (text == 'o') return '○';
    if (c >= 0xE000 && c <= 0xF8FF) return '•';
    return text;
  }

  static String _number(int n, String fmt) {
    switch (fmt) {
      case 'lowerLetter':
        return _letters(n).toLowerCase();
      case 'upperLetter':
        return _letters(n);
      case 'lowerRoman':
        return _roman(n).toLowerCase();
      case 'upperRoman':
        return _roman(n);
      case 'decimalZero':
        return n < 10 ? '0$n' : '$n';
      default:
        return '$n';
    }
  }

  static String _letters(int n) {
    final sb = StringBuffer();
    var v = n;
    while (v > 0) {
      v--;
      sb.write(String.fromCharCode(65 + v % 26));
      v ~/= 26;
    }
    return sb.toString().split('').reversed.join();
  }

  static String _roman(int n) {
    const vals = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
    const syms = ['M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I'];
    var v = n;
    final sb = StringBuffer();
    for (var i = 0; i < vals.length; i++) {
      while (v >= vals[i]) {
        sb.write(syms[i]);
        v -= vals[i];
      }
    }
    return sb.toString();
  }
}
