import 'dart:math' as math;
import 'dart:ui';

import '../model/blocks.dart';
import '../model/border.dart';
import 'laid_block.dart';
import 'layout_env.dart';
import 'paragraph_decor.dart';
import 'stack_layout.dart';

class LaidCell {
  LaidCell({required this.cell, required this.content, required this.x, required this.width, required this.margins, required this.rowSpan, required this.contentHeight});

  final TableCell cell;
  final Laid? content;
  final double x, width, contentHeight;

  /// left, top, right, bottom.
  final List<double> margins;

  /// Rows this cell covers (vertical merge).
  final int rowSpan;
}

class LaidRow {
  LaidRow(this.cells, this.height, this.isHeader);

  final List<LaidCell> cells;
  double height;
  final bool isHeader;
}

/// A table with every row's height known.
class LaidTable implements Laid {
  LaidTable(this.block, this.rows, this.colX, this.width);

  final TableBlock block;
  final List<LaidRow> rows;

  /// Left edge of each grid column (length = columns + 1), relative to the table.
  final List<double> colX;
  final double width;

  @override
  double get height => rows.fold(0.0, (s, r) => s + r.height);

  double heightOf(int from, int to) {
    var h = 0.0;
    for (var i = from; i < to; i++) {
      h += rows[i].height;
    }
    return h;
  }

  @override
  void paint(Canvas canvas, double x, double y) => paintRows(canvas, x, y, [for (var i = 0; i < rows.length; i++) i]);

  /// Draws the given rows one under the other starting at ([x], [y]).
  void paintRows(Canvas canvas, double x, double y, List<int> which) {
    // First pass: backgrounds, second: contents, third: borders (so lines sit on top).
    for (var pass = 0; pass < 3; pass++) {
      var cy = y;
      for (final r in which) {
        final row = rows[r];
        for (final c in row.cells) {
          if (c.cell.vMerge == 'continue') continue;
          final h = _cellHeight(r, c, which);
          final rect = Rect.fromLTWH(x + c.x, cy, c.width, h);
          if (pass == 0 && c.cell.shade != null) canvas.drawRect(rect, Paint()..color = Color(c.cell.shade!));
          if (pass == 1 && c.content != null) {
            final inner = h - c.margins[1] - c.margins[3];
            var dy = 0.0;
            if (c.cell.vAlign == 'center') dy = math.max(0, (inner - c.contentHeight) / 2);
            if (c.cell.vAlign == 'bottom') dy = math.max(0, inner - c.contentHeight);
            canvas.save();
            canvas.clipRect(rect);
            c.content!.paint(canvas, rect.left + c.margins[0], rect.top + c.margins[1] + dy);
            canvas.restore();
          }
          if (pass == 2) _borders(canvas, rect, r, c);
        }
        cy += row.height;
      }
    }
  }

  double _cellHeight(int r, LaidCell c, List<int> which) {
    var h = 0.0;
    for (var i = r; i < r + c.rowSpan && i < rows.length; i++) {
      h += rows[i].height;
    }
    return h;
  }

  void _borders(Canvas canvas, Rect rect, int r, LaidCell c) {
    final b = block.borders;
    final cell = c.cell;
    final lastRow = r + c.rowSpan >= rows.length;
    final lastCol = cell.colStart + cell.span >= block.columns.length;
    final top = cell.borderTop ?? (r == 0 ? b.top : b.insideH);
    final bottom = cell.borderBottom ?? (lastRow ? b.bottom : b.insideH);
    final left = cell.borderLeft ?? (cell.colStart == 0 ? b.left : b.insideV);
    final right = cell.borderRight ?? (lastCol ? b.right : b.insideV);
    void line(DocxBorder? bd, Offset a, Offset d) {
      if (bd != null) paintBorderLine(canvas, bd, a, d);
    }

    line(top, rect.topLeft, rect.topRight);
    line(bottom, rect.bottomLeft, rect.bottomRight);
    line(left, rect.topLeft, rect.bottomLeft);
    line(right, rect.topRight, rect.bottomRight);
  }

  @override
  void dispose() {
    for (final r in rows) {
      for (final c in r.cells) {
        c.content?.dispose();
      }
    }
  }
}

/// Lays out [t] in [available] points of width.
LaidTable layoutTable(TableBlock t, double available, LayoutEnv env) {
  var cols = [...t.columns];
  final nCols = cols.length;
  if (nCols == 0) return LaidTable(t, const [], const [0], available);
  if (cols.any((w) => w <= 0)) {
    final known = cols.where((w) => w > 0).fold(0.0, (a, b) => a + b);
    final missing = cols.where((w) => w <= 0).length;
    final each = math.max(10.0, (available - known) / math.max(1, missing));
    cols = [for (final w in cols) w > 0 ? w : each];
  }
  final colX = <double>[0];
  for (final w in cols) {
    colX.add(colX.last + w);
  }
  final rows = <LaidRow>[];
  final trs = t.rows;
  for (var r = 0; r < trs.length; r++) {
    final tr = trs[r];
    final cells = <LaidCell>[];
    var rowH = 0.0;
    for (final cell in tr.cells) {
      final x0 = colX[math.min(cell.colStart, nCols)];
      final x1 = colX[math.min(cell.colStart + cell.span, nCols)];
      final m = cell.margins ?? t.cellMargins;
      var span = 1;
      if (cell.vMerge == 'restart') {
        for (var k = r + 1; k < trs.length; k++) {
          final below = trs[k].cells.where((c) => c.colStart == cell.colStart).firstOrNull;
          if (below?.vMerge == 'continue') {
            span++;
          } else {
            break;
          }
        }
      }
      Laid? content;
      var ch = 0.0;
      if (cell.vMerge != 'continue') {
        final stack = layoutBlocks(cell.blocks, math.max(10.0, x1 - x0 - m[0] - m[2]), env);
        content = stack;
        ch = stack.height;
      }
      cells.add(LaidCell(cell: cell, content: content, x: x0, width: x1 - x0, margins: m, rowSpan: span, contentHeight: ch));
      if (span == 1 && cell.vMerge != 'continue') rowH = math.max(rowH, ch + m[1] + m[3]);
    }
    if (tr.height != null) rowH = tr.exactHeight ? tr.height! : math.max(rowH, tr.height!);
    rows.add(LaidRow(cells, rowH, tr.isHeader));
  }
  // A merged cell taller than the rows it covers makes its last row taller.
  for (var r = 0; r < rows.length; r++) {
    for (final c in rows[r].cells) {
      if (c.rowSpan > 1) {
        final need = c.contentHeight + c.margins[1] + c.margins[3];
        var have = 0.0;
        for (var k = r; k < r + c.rowSpan; k++) {
          have += rows[k].height;
        }
        if (need > have) rows[r + c.rowSpan - 1].height += need - have;
      }
    }
  }
  return LaidTable(t, rows, colX, colX.last);
}
