import 'package:xml/xml.dart';

import '../../docx/model/border.dart';
import '../../docx/parse/drawing_color.dart';
import '../../docx/parse/xml_helpers.dart';
import 'fill_parser.dart';
import 'ppt_context.dart';

/// What one part of a table style (whole table, header row, band ...) says.
class StylePart {
  const StylePart({
    this.fill,
    this.text,
    this.bold,
    this.left,
    this.right,
    this.top,
    this.bottom,
    this.insideH,
    this.insideV,
  });

  final int? fill, text;
  final bool? bold;
  final DocxBorder? left, right, top, bottom, insideH, insideV;
}

/// A table style reduced to what is drawn.
class TableStyle {
  const TableStyle(this.parts);

  final Map<String, StylePart> parts;

  StylePart? operator [](String name) => parts[name];

  static const _names = [
    'wholeTbl',
    'band1H',
    'band2H',
    'band1V',
    'band2V',
    'lastCol',
    'firstCol',
    'lastRow',
    'firstRow',
  ];

  factory TableStyle.parse(XmlElement style, PptxContext ctx) {
    final parts = <String, StylePart>{};
    for (final n in _names) {
      final e = style.child(n);
      if (e == null) continue;
      final tx = e.child('tcTxStyle');
      final tc = e.child('tcStyle');
      final bdr = tc?.child('tcBdr');
      DocxBorder? side(String name) {
        final b = bdr?.child(name);
        if (b == null) return null;
        final ln = b.child('ln');
        if (ln != null) {
          if (ln.child('noFill') != null)
            return const DocxBorder(width: 0, style: 'nil');
          final c = solidColor(ln, ctx.theme);
          final w = (num.tryParse(ln.attr('w') ?? '') ?? 12700) * emuToPt;
          return DocxBorder(width: w, color: c);
        }
        final ref = b.child('lnRef');
        final c = colorOfChild(ref, ctx);
        return c == null ? null : DocxBorder(width: 1, color: c);
      }

      int? fill;
      final f = tc?.child('fill');
      if (f != null) fill = solidColor(f, ctx.theme);
      final fr = tc?.child('fillRef');
      fill ??= colorOfChild(fr, ctx);
      parts[n] = StylePart(
        fill: fill,
        text:
            colorOfChild(tx?.child('fontRef'), ctx) ??
            solidColor(tx, ctx.theme),
        bold: tx?.attr('b') == null ? null : tx!.attr('b') == 'on',
        left: side('left'),
        right: side('right'),
        top: side('top'),
        bottom: side('bottom'),
        insideH: side('insideH'),
        insideV: side('insideV'),
      );
    }
    return TableStyle(parts);
  }

  /// Look of PowerPoint's usual "Medium Style 2 - Accent 1", used when the file
  /// only names a built-in style that it does not define itself.
  factory TableStyle.builtIn(PptxContext ctx) {
    final accent = ctx.theme.colorOf('accent1') ?? 0xFF4472C4;
    final white = ctx.theme.colorOf('lt1') ?? 0xFFFFFFFF;
    final dark = ctx.theme.colorOf('dk1') ?? 0xFF000000;
    int mix(double t) {
      int ch(int shift) =>
          (255 - (255 - ((accent >> shift) & 0xFF)) * t).round().clamp(0, 255);
      return 0xFF000000 | (ch(16) << 16) | (ch(8) << 8) | ch(0);
    }

    final line = DocxBorder(width: 1, color: white);
    return TableStyle({
      'wholeTbl': StylePart(
        fill: mix(0.2),
        text: dark,
        left: line,
        right: line,
        top: line,
        bottom: line,
        insideH: line,
        insideV: line,
      ),
      'band1H': StylePart(fill: mix(0.4)),
      'band1V': StylePart(fill: mix(0.4)),
      'firstRow': StylePart(
        fill: accent,
        text: white,
        bold: true,
        bottom: DocxBorder(width: 3, color: white),
      ),
      'lastRow': StylePart(
        fill: accent,
        text: white,
        bold: true,
        top: DocxBorder(width: 3, color: white),
      ),
      'firstCol': StylePart(fill: accent, text: white, bold: true),
      'lastCol': StylePart(fill: accent, text: white, bold: true),
    });
  }
}
