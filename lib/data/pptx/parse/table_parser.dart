import 'package:xml/xml.dart';

import '../../docx/model/blocks.dart';
import '../../docx/model/border.dart';
import '../../docx/model/run_props.dart';
import '../../docx/parse/drawing_color.dart';
import '../../docx/parse/xml_helpers.dart';
import 'fill_parser.dart';
import '../model/slide_model.dart';
import 'ppt_context.dart';
import 'table_style.dart';
import 'text_body_parser.dart';
import 'text_levels.dart';

/// Reads an `a:tbl` into the Word table model (drawn by the Word table layout).
TableBlock? parseTable(
  XmlElement tbl,
  PptxContext ctx,
  ListStyle defaults, {
  double widthScale = 1,
  double heightScale = 1,
}) {
  final cols = [
    for (final g
        in tbl.child('tblGrid')?.kids('gridCol') ?? const <XmlElement>[])
      emuOf(g.attr('w')) * widthScale,
  ];
  if (cols.isEmpty) return null;
  final pr = tbl.child('tblPr');
  bool flag(String n) => pr?.attr(n) == '1' || pr?.attr(n) == 'true';
  final firstRow = flag('firstRow'),
      lastRow = flag('lastRow'),
      firstCol = flag('firstCol'),
      lastCol = flag('lastCol');
  final bandRow = flag('bandRow'), bandCol = flag('bandCol');

  final styleId = pr?.child('tableStyleId')?.innerText.trim();
  TableStyle? style;
  if (styleId != null && styleId.isNotEmpty) {
    final xml = ctx.tableStyles[styleId];
    style = xml == null ? TableStyle.builtIn(ctx) : TableStyle.parse(xml, ctx);
  }

  final trs = tbl.kids('tr').toList();
  final rows = <TableRow>[];
  for (var r = 0; r < trs.length; r++) {
    final tr = trs[r];
    final cells = <TableCell>[];
    var col = 0;
    final tcs = tr.kids('tc').toList();
    for (final tc in tcs) {
      final span = (int.tryParse(tc.attr('gridSpan') ?? '') ?? 1).clamp(
        1,
        cols.length,
      );
      if (tc.attr('hMerge') == '1' || tc.attr('hMerge') == 'true') {
        col++;
        continue;
      }
      final isLastCol = col + span >= cols.length;
      final isLastRow = r == trs.length - 1;
      final vMerge = (tc.attr('vMerge') == '1' || tc.attr('vMerge') == 'true')
          ? 'continue'
          : ((int.tryParse(tc.attr('rowSpan') ?? '') ?? 1) > 1
                ? 'restart'
                : null);

      // Style parts that apply, weakest first.
      final applied = <StylePart>[];
      if (style != null) {
        final whole = style['wholeTbl'];
        if (whole != null) applied.add(whole);
        final dataRow = r - (firstRow ? 1 : 0);
        if (bandRow && dataRow >= 0 && !(lastRow && isLastRow)) {
          final b = style[dataRow.isEven ? 'band1H' : 'band2H'];
          if (b != null) applied.add(b);
        }
        if (bandCol) {
          final b =
              style[(col - (firstCol ? 1 : 0)).isEven ? 'band1V' : 'band2V'];
          if (b != null && col - (firstCol ? 1 : 0) >= 0) applied.add(b);
        }
        if (firstCol && col == 0 && style['firstCol'] != null)
          applied.add(style['firstCol']!);
        if (lastCol && isLastCol && style['lastCol'] != null)
          applied.add(style['lastCol']!);
        if (lastRow && isLastRow && style['lastRow'] != null)
          applied.add(style['lastRow']!);
        if (firstRow && r == 0 && style['firstRow'] != null)
          applied.add(style['firstRow']!);
      }
      int? fill, text;
      bool? bold;
      for (final p in applied) {
        fill = p.fill ?? fill;
        text = p.text ?? text;
        bold = p.bold ?? bold;
      }

      final tcPr = tc.child('tcPr');
      if (hasFillSpec(tcPr)) fill = _directFill(tcPr, ctx);

      // Borders: a cell's own line, else the style's (outer edge or between cells).
      DocxBorder? own(String name) {
        final ln = tcPr?.child(name);
        if (ln == null) return null;
        if (ln.child('noFill') != null)
          return const DocxBorder(width: 0, style: 'nil');
        final c = solidColor(ln, ctx.theme);
        if (c == null) return null;
        return DocxBorder(
          width: (num.tryParse(ln.attr('w') ?? '') ?? 12700) * emuToPt,
          color: c,
        );
      }

      DocxBorder? styled(
        DocxBorder? Function(StylePart) pick,
        DocxBorder? Function(StylePart) pickInside,
        bool outer,
      ) {
        DocxBorder? out;
        for (final p in applied) {
          out = (outer ? pick(p) : pickInside(p)) ?? out;
        }
        return out;
      }

      final top = own('lnT') ?? styled((p) => p.top, (p) => p.insideH, r == 0);
      final bottom =
          own('lnB') ?? styled((p) => p.bottom, (p) => p.insideH, isLastRow);
      final left =
          own('lnL') ?? styled((p) => p.left, (p) => p.insideV, col == 0);
      final right =
          own('lnR') ?? styled((p) => p.right, (p) => p.insideV, isLastCol);

      final settings = TextBodySettings(
        baseRun: RunProps(color: text, bold: bold),
      );
      final blocks = vMerge == 'continue'
          ? const <Block>[]
          : parseTextBody(tc.child('txBody'), ctx, defaults, settings);
      double? m(String n) {
        final v = num.tryParse(tcPr?.attr(n) ?? '');
        return v == null ? null : v * emuToPt;
      }

      final hasMargins = [
        'marL',
        'marT',
        'marR',
        'marB',
      ].any((n) => tcPr?.attr(n) != null);
      cells.add(
        TableCell(
          blocks: blocks,
          colStart: col,
          span: span,
          vMerge: vMerge,
          shade: fill,
          borderTop: top,
          borderBottom: bottom,
          borderLeft: left,
          borderRight: right,
          margins: hasMargins
              ? [
                  m('marL') ?? 7.2,
                  m('marT') ?? 3.6,
                  m('marR') ?? 7.2,
                  m('marB') ?? 3.6,
                ]
              : null,
          vAlign: switch (tcPr?.attr('anchor')) {
            'ctr' => 'center',
            'b' => 'bottom',
            _ => 'top',
          },
        ),
      );
      col += span;
    }
    final h = emuOf(tr.attr('h')) * heightScale;
    rows.add(TableRow(cells: cells, height: h > 0 ? h : null, isHeader: false));
  }
  return TableBlock(
    columns: cols,
    rows: rows,
    borders: const TableBorders(),
    cellMargins: const [7.2, 3.6, 7.2, 3.6],
    declaredWidth: cols.fold<double>(0, (a, b) => a + b),
  );
}

int? _directFill(XmlElement? tcPr, PptxContext ctx) {
  final f = parseFill(tcPr, ctx);
  return f is SolidFill
      ? f.color
      : (f is GradientFill && f.stops.isNotEmpty ? f.stops.first : null);
}
