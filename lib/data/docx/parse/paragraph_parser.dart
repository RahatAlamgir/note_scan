import 'package:xml/xml.dart';

import '../model/blocks.dart';
import '../model/inlines.dart';
import '../model/run_props.dart';
import 'drawing_parser.dart';
import 'parse_context.dart';
import 'xml_helpers.dart';

class _Field {
  _Field();

  final instr = StringBuffer();
  bool inResult = false;
  bool replaced = false;
}

/// Turns `w:p` elements into [ParagraphBlock]s. Keeps the state of complex
/// fields (page numbers, table of contents) between paragraphs.
class ParagraphParser {
  ParagraphParser(this.ctx);

  final ParseContext ctx;
  final List<_Field> _fields = [];

  /// Text that is drawn at the moment: not field code, not a replaced field result.
  bool get _visible => _fields.every((f) => f.inResult && !f.replaced);

  ParagraphBlock parse(XmlElement p, {TableTextStyle table = const TableTextStyle()}) {
    final pPrEl = p.child('pPr');
    final direct = ctx.props.para(pPrEl);
    final styleId = pPrEl?.childAttr('pStyle') ?? ctx.styles.defaultParaStyle;
    var props = ctx.styles.defaultPara.merge(table.para).merge(ctx.styles.paraStyle(styleId));
    final numId = direct.numId ?? props.numId;
    final level = direct.numLevel ?? props.numLevel ?? 0;
    final label = ctx.numbering.next(numId, level);
    if (label != null) props = props.merge(label.pPr);
    props = props.merge(direct);
    final markDirect = ctx.props.run(pPrEl?.child('rPr'));
    final mark = ctx.styles.effectiveRun(paraStyle: styleId, direct: markDirect, tableStyle: table.run);
    final inlines = <Inline>[];
    _children(p, inlines, styleId, table.run);
    return ParagraphBlock(
      props: props,
      inlines: inlines,
      styleId: styleId,
      label: label?.text.isEmpty ?? true ? null : label!.text,
      labelProps: mark.merge(label?.rPr),
      markProps: mark,
    );
  }

  void _children(XmlElement parent, List<Inline> out, String? paraStyle, RunProps tableRun) {
    for (final e in parent.childElements) {
      switch (e.name.local) {
        case 'r':
          _run(e, out, paraStyle, tableRun);
        case 'hyperlink' || 'smartTag' || 'ins' || 'sdtContent' || 'customXml' || 'fldSimple':
          if (e.name.local == 'fldSimple') {
            final instr = (e.attr('instr') ?? '').trim().toUpperCase();
            if (instr.startsWith('PAGE') || instr.startsWith('NUMPAGES')) {
              final rPr = e.child('r')?.child('rPr');
              final props = ctx.styles.effectiveRun(paraStyle: paraStyle, direct: ctx.props.run(rPr), tableStyle: tableRun);
              out.add(FieldInline(instr.startsWith('NUMPAGES') ? 'NUMPAGES' : 'PAGE', props));
              continue;
            }
          }
          _children(e, out, paraStyle, tableRun);
        case 'sdt':
          final content = e.child('sdtContent');
          if (content != null) _children(content, out, paraStyle, tableRun);
        case 'AlternateContent':
          final choice = e.child('Choice') ?? e.child('Fallback');
          if (choice != null) _children(choice, out, paraStyle, tableRun);
      }
    }
  }

  void _run(XmlElement r, List<Inline> out, String? paraStyle, RunProps tableRun) {
    final rPr = r.child('rPr');
    final props = ctx.styles.effectiveRun(
      paraStyle: paraStyle,
      charStyle: rPr?.childAttr('rStyle'),
      direct: ctx.props.run(rPr),
      tableStyle: tableRun,
    );
    for (final c in r.childElements) {
      switch (c.name.local) {
        case 'fldChar':
          _fieldChar(c, out, props);
        case 'instrText':
          if (_fields.isNotEmpty && !_fields.last.inResult) _fields.last.instr.write(c.innerText);
        case 't':
          if (_visible && c.innerText.isNotEmpty) out.add(TextInline(c.innerText, props));
        case 'noBreakHyphen':
          if (_visible) out.add(TextInline('‑', props));
        case 'sym':
          if (_visible) {
            final code = int.tryParse(c.attr('char') ?? '', radix: 16);
            out.add(TextInline(code == null || code >= 0xE000 ? '•' : String.fromCharCode(code), props));
          }
        case 'tab' || 'ptab':
          if (_visible) out.add(TabInline(props));
        case 'br':
          if (_visible) {
            final type = c.attr('type');
            out.add(BreakInline(page: type == 'page' || type == 'column', props: props));
          }
        case 'cr':
          if (_visible) out.add(BreakInline(props: props));
        case 'drawing':
          if (_visible) {
            final img = parseDrawing(c, ctx);
            if (img != null) out.add(img);
          }
        case 'AlternateContent':
          final choice = c.child('Choice') ?? c.child('Fallback');
          final d = choice?.deep('drawing');
          if (_visible && d != null) {
            final img = parseDrawing(d, ctx);
            if (img != null) out.add(img);
          }
      }
    }
  }

  void _fieldChar(XmlElement c, List<Inline> out, RunProps props) {
    switch (c.attr('fldCharType')) {
      case 'begin':
        _fields.add(_Field());
      case 'separate':
        if (_fields.isEmpty) return;
        final f = _fields.last;
        f.inResult = true;
        final code = f.instr.toString().trim().toUpperCase();
        if (code.startsWith('PAGE') || code.startsWith('NUMPAGES')) {
          f.replaced = true;
          out.add(FieldInline(code.startsWith('NUMPAGES') ? 'NUMPAGES' : 'PAGE', props));
        }
      case 'end':
        if (_fields.isNotEmpty) _fields.removeLast();
    }
  }
}
