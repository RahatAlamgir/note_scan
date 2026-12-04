import 'package:xml/xml.dart';

import '../model/blocks.dart';
import '../model/border.dart';
import '../model/para_props.dart';
import '../model/run_props.dart';
import 'parse_context.dart';
import 'xml_helpers.dart';

/// Reads the formatting a table style gives to one kind of cell
/// (whole table, first row, banded rows ...).
class _CondFormat {
  _CondFormat({this.run = const RunProps(), this.para = const ParaProps(), this.shade, this.borders = const {}});

  final RunProps run;
  final ParaProps para;
  final int? shade;
  final Map<String, DocxBorder?> borders;
}

/// Reads `w:tbl` into a [TableBlock].
class TableParser {
  TableParser(this.ctx, this.parseCell);

  final ParseContext ctx;

  /// Parses the paragraphs / tables inside one cell with the given text style.
  final List<Block> Function(XmlElement cell, TableTextStyle style) parseCell;

  static const _defaultMargins = [5.4, 0.0, 5.4, 0.0];

  TableBlock parse(XmlElement tbl) {
    final tblPr = tbl.child('tblPr');
    final styleId = tblPr?.childAttr('tblStyle') ?? ctx.styles.defaultTableStyle;
    final chain = ctx.styles.chain(styleId);
    var borders = const TableBorders();
    var margins = [..._defaultMargins];
    final conds = <String, _CondFormat>{};
    for (final s in chain) {
      final stPr = s.element.child('tblPr');
      borders = _mergeBorders(borders, _tableBorders(stPr?.child('tblBorders')));
      margins = _margins(stPr?.child('tblCellMar'), margins);
      conds['whole'] = _merge(conds['whole'], _CondFormat(run: s.rPr, para: s.pPr, shade: ctx.props.shading(s.element.child('tcPr')?.child('shd')), borders: _cellBorders(s.element.child('tcPr')?.child('tcBorders'))));
      for (final c in s.element.kids('tblStylePr')) {
        final type = c.attr('type');
        if (type == null) continue;
        conds[type] = _merge(
          conds[type],
          _CondFormat(
            run: ctx.props.run(c.child('rPr')),
            para: ctx.props.para(c.child('pPr')),
            shade: ctx.props.shading(c.child('tcPr')?.child('shd')),
            borders: _cellBorders(c.child('tcPr')?.child('tcBorders')),
          ),
        );
      }
    }
    borders = _mergeBorders(borders, _tableBorders(tblPr?.child('tblBorders')));
    margins = _margins(tblPr?.child('tblCellMar'), margins);

    final look = tblPr?.child('tblLook');
    final mask = int.tryParse(look?.attr('val') ?? '', radix: 16) ?? 0;
    bool flag(String name, int bit) {
      final v = look?.attr(name);
      if (v != null) return v == '1' || v == 'true';
      return mask & bit != 0;
    }

    final firstRow = flag('firstRow', 0x20), lastRow = flag('lastRow', 0x40);
    final firstCol = flag('firstColumn', 0x80), lastCol = flag('lastColumn', 0x100);
    final hBand = !flag('noHBand', 0x200), vBand = !flag('noVBand', 0x400);

    final columns = [for (final g in tbl.child('tblGrid')?.kids('gridCol') ?? const <XmlElement>[]) twips(g.attr('w')) ?? 0];
    final trs = tbl.kids('tr').toList();
    final rows = <TableRow>[];
    for (var r = 0; r < trs.length; r++) {
      final tr = trs[r];
      final trPr = tr.child('trPr');
      final height = twips(trPr?.child('trHeight')?.attr('val'));
      final exact = trPr?.child('trHeight')?.attr('hRule') == 'exact';
      var col = int.tryParse(trPr?.childAttr('gridBefore') ?? '') ?? 0;
      final cells = <TableCell>[];
      final tcs = tr.kids('tc').toList();
      for (var c = 0; c < tcs.length; c++) {
        final tc = tcs[c];
        final tcPr = tc.child('tcPr');
        final span = int.tryParse(tcPr?.childAttr('gridSpan') ?? '') ?? 1;
        final vm = tcPr?.child('vMerge');
        final vMerge = vm == null ? null : (vm.attr('val') == 'restart' ? 'restart' : 'continue');
        final isFirstRow = firstRow && r == 0;
        final isLastRow = lastRow && r == trs.length - 1 && r > 0;
        final isFirstCol = firstCol && col == 0;
        final isLastCol = lastCol && c == tcs.length - 1 && c > 0;
        final dataRow = r - (firstRow ? 1 : 0);
        final applied = <_CondFormat>[
          if (conds['whole'] != null) conds['whole']!,
          if (hBand && !isFirstRow && !isLastRow && conds[dataRow.isEven ? 'band1Horz' : 'band2Horz'] != null) conds[dataRow.isEven ? 'band1Horz' : 'band2Horz']!,
          if (vBand && !isFirstCol && !isLastCol && conds[col.isEven ? 'band1Vert' : 'band2Vert'] != null) conds[col.isEven ? 'band1Vert' : 'band2Vert']!,
          if (isFirstCol && conds['firstCol'] != null) conds['firstCol']!,
          if (isLastCol && conds['lastCol'] != null) conds['lastCol']!,
          if (isLastRow && conds['lastRow'] != null) conds['lastRow']!,
          if (isFirstRow && conds['firstRow'] != null) conds['firstRow']!,
        ];
        var text = const TableTextStyle();
        int? shade;
        final cellBorders = <String, DocxBorder?>{};
        for (final f in applied) {
          text = TableTextStyle(para: text.para.merge(f.para), run: text.run.merge(f.run));
          shade = f.shade ?? shade;
          cellBorders.addAll({for (final e in f.borders.entries) if (e.value != null) e.key: e.value});
        }
        final direct = _cellBorders(tcPr?.child('tcBorders'));
        cellBorders.addAll({for (final e in direct.entries) if (e.value != null) e.key: e.value});
        final shd = ctx.props.shading(tcPr?.child('shd'));
        final tcMar = tcPr?.child('tcMar');
        cells.add(
          TableCell(
            blocks: parseCell(tc, text),
            colStart: col,
            span: span,
            vMerge: vMerge,
            shade: shd ?? shade,
            borderTop: cellBorders['top'],
            borderLeft: cellBorders['left'],
            borderBottom: cellBorders['bottom'],
            borderRight: cellBorders['right'],
            margins: tcMar == null ? null : _margins(tcMar, margins),
            vAlign: tcPr?.childAttr('vAlign') ?? 'top',
          ),
        );
        col += span;
      }
      rows.add(TableRow(cells: cells, height: height, exactHeight: exact, isHeader: trPr?.child('tblHeader') != null));
    }
    final usedCols = rows.fold<int>(0, (m, r) => r.cells.fold<int>(m, (mm, c) => c.colStart + c.span > mm ? c.colStart + c.span : mm));
    while (columns.length < usedCols) {
      columns.add(0);
    }
    final w = tblPr?.child('tblW');
    final declared = w?.attr('type') == 'dxa' ? twips(w?.attr('w')) : null;
    return TableBlock(
      columns: columns,
      rows: rows,
      borders: borders,
      cellMargins: margins,
      indent: twips(tblPr?.child('tblInd')?.attr('w')) ?? 0,
      align: tblPr?.childAttr('jc') ?? 'left',
      declaredWidth: declared,
    );
  }

  static _CondFormat _merge(_CondFormat? a, _CondFormat b) {
    if (a == null) return b;
    return _CondFormat(
      run: a.run.merge(b.run),
      para: a.para.merge(b.para),
      shade: b.shade ?? a.shade,
      borders: {...a.borders, for (final e in b.borders.entries) if (e.value != null) e.key: e.value},
    );
  }

  TableBorders _tableBorders(XmlElement? b) {
    if (b == null) return const TableBorders();
    return TableBorders(
      top: ctx.props.border(b.child('top')),
      left: ctx.props.border(b.child('left') ?? b.child('start')),
      bottom: ctx.props.border(b.child('bottom')),
      right: ctx.props.border(b.child('right') ?? b.child('end')),
      insideH: ctx.props.border(b.child('insideH')),
      insideV: ctx.props.border(b.child('insideV')),
    );
  }

  TableBorders _mergeBorders(TableBorders a, TableBorders b) => TableBorders(
        top: b.top ?? a.top,
        left: b.left ?? a.left,
        bottom: b.bottom ?? a.bottom,
        right: b.right ?? a.right,
        insideH: b.insideH ?? a.insideH,
        insideV: b.insideV ?? a.insideV,
      );

  Map<String, DocxBorder?> _cellBorders(XmlElement? b) {
    if (b == null) return const {};
    return {
      'top': ctx.props.border(b.child('top')),
      'left': ctx.props.border(b.child('left') ?? b.child('start')),
      'bottom': ctx.props.border(b.child('bottom')),
      'right': ctx.props.border(b.child('right') ?? b.child('end')),
    };
  }

  /// [left, top, right, bottom] margins; unspecified sides keep [base].
  List<double> _margins(XmlElement? m, List<double> base) {
    if (m == null) return base;
    double? side(String a, String b) => twips((m.child(a) ?? m.child(b))?.attr('w'));
    return [
      side('left', 'start') ?? base[0],
      side('top', 'top') ?? base[1],
      side('right', 'end') ?? base[2],
      side('bottom', 'bottom') ?? base[3],
    ];
  }
}
