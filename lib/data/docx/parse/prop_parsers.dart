import 'package:xml/xml.dart';

import '../model/border.dart';
import '../model/para_props.dart';
import '../model/run_props.dart';
import 'theme_parser.dart';
import 'xml_helpers.dart';

/// Reads `w:rPr`, `w:pPr` and similar property blocks into model objects.
class PropParsers {
  const PropParsers(this.theme);

  final DocxTheme theme;

  int? _color(XmlElement? e) {
    if (e == null) return null;
    final c = hexColor(e.attr('val')) ?? hexColor(e.attr('fill'));
    return c ?? theme.colorOf(e.attr('themeColor') ?? e.attr('themeFill'));
  }

  /// Colour of a `w:shd` element (the fill).
  int? shading(XmlElement? shd) {
    if (shd == null) return null;
    final fill = hexColor(shd.attr('fill')) ?? theme.colorOf(shd.attr('themeFill'));
    if (fill != null) return fill;
    return null;
  }

  static const _highlights = {
    'yellow': 0xFFFFFF00, 'green': 0xFF00FF00, 'cyan': 0xFF00FFFF, 'magenta': 0xFFFF00FF, 'blue': 0xFF0000FF,
    'red': 0xFFFF0000, 'darkBlue': 0xFF000080, 'darkCyan': 0xFF008080, 'darkGreen': 0xFF008000,
    'darkMagenta': 0xFF800080, 'darkRed': 0xFF800000, 'darkYellow': 0xFF808000, 'darkGray': 0xFF808080,
    'lightGray': 0xFFC0C0C0, 'black': 0xFF000000, 'white': 0xFFFFFFFF,
  };

  RunProps run(XmlElement? rPr) {
    if (rPr == null) return const RunProps();
    final fonts = rPr.child('rFonts');
    String? font;
    if (fonts != null) {
      font = theme.fontOf(fonts.attr('asciiTheme')) ?? fonts.attr('ascii') ?? theme.fontOf(fonts.attr('hAnsiTheme')) ?? fonts.attr('hAnsi');
    }
    final sz = num.tryParse(rPr.childAttr('sz') ?? '');
    final u = rPr.childAttr('u');
    final va = rPr.childAttr('vertAlign');
    final hl = rPr.childAttr('highlight');
    final spacing = twips(rPr.childAttr('spacing'));
    final color = rPr.child('color');
    return RunProps(
      font: font,
      size: sz == null ? null : sz / 2.0,
      bold: rPr.toggle('b'),
      italic: rPr.toggle('i'),
      strike: rPr.toggle('strike') ?? rPr.toggle('dstrike'),
      underline: u,
      color: color == null ? null : (_color(color) ?? (color.attr('val') == 'auto' ? 0xFF000000 : null)),
      highlight: hl == null ? null : _highlights[hl],
      shade: shading(rPr.child('shd')),
      vertAlign: va == 'superscript' ? 1 : (va == 'subscript' ? -1 : (va == 'baseline' ? 0 : null)),
      caps: rPr.toggle('caps'),
      smallCaps: rPr.toggle('smallCaps'),
      hidden: rPr.toggle('vanish'),
      spacing: spacing,
    );
  }

  DocxBorder? border(XmlElement? b) {
    if (b == null) return null;
    final style = b.attr('val') ?? 'single';
    if (style == 'nil' || style == 'none') return const DocxBorder(width: 0, style: 'nil');
    return DocxBorder(
      width: eighths(b.attr('sz')) ?? 0.5,
      color: hexColor(b.attr('color')) ?? theme.colorOf(b.attr('themeColor')),
      style: style,
      space: num.tryParse(b.attr('space') ?? '')?.toDouble() ?? 0,
    );
  }

  ParaProps para(XmlElement? pPr) {
    if (pPr == null) return const ParaProps();
    final spacing = pPr.child('spacing');
    final ind = pPr.child('ind');
    final borders = pPr.child('pBdr');
    final num_ = pPr.child('numPr');
    final jc = pPr.childAttr('jc');
    double? left, right, first;
    if (ind != null) {
      left = twips(ind.attr('left') ?? ind.attr('start'));
      right = twips(ind.attr('right') ?? ind.attr('end'));
      final hanging = twips(ind.attr('hanging'));
      first = hanging != null ? -hanging : twips(ind.attr('firstLine'));
      final lc = num.tryParse(ind.attr('leftChars') ?? '');
      if (left == null && lc != null) left = lc / 100 * 11;
    }
    double? line;
    String? rule;
    if (spacing != null) {
      final l = num.tryParse(spacing.attr('line') ?? '');
      rule = spacing.attr('lineRule') ?? (l != null ? 'auto' : null);
      if (l != null) line = rule == 'auto' ? l / 240.0 : l / 20.0;
    }
    final tabs = <TabStop>[];
    for (final t in pPr.child('tabs')?.kids('tab') ?? const <XmlElement>[]) {
      final pos = twips(t.attr('pos'));
      if (pos != null) tabs.add(TabStop(pos, t.attr('val') ?? 'left', t.attr('leader') ?? 'none'));
    }
    return ParaProps(
      align: switch (jc) { 'center' => 'center', 'right' || 'end' => 'right', 'both' || 'distribute' => 'both', 'left' || 'start' => 'left', _ => null },
      before: twips(spacing?.attr('before')),
      after: twips(spacing?.attr('after')),
      line: line,
      lineRule: rule,
      left: left,
      right: right,
      firstLine: first,
      keepNext: pPr.toggle('keepNext'),
      keepLines: pPr.toggle('keepLines'),
      pageBreakBefore: pPr.toggle('pageBreakBefore'),
      widowControl: pPr.toggle('widowControl'),
      contextual: pPr.toggle('contextualSpacing'),
      shade: shading(pPr.child('shd')),
      borderTop: border(borders?.child('top')),
      borderBottom: border(borders?.child('bottom')),
      borderLeft: border(borders?.child('left')),
      borderRight: border(borders?.child('right')),
      tabs: tabs.isEmpty ? null : tabs,
      numId: int.tryParse(num_?.childAttr('numId') ?? ''),
      numLevel: int.tryParse(num_?.childAttr('ilvl') ?? ''),
      outline: int.tryParse(pPr.childAttr('outlineLvl') ?? ''),
    );
  }
}
