import 'border.dart';
import 'inlines.dart';
import 'para_props.dart';
import 'run_props.dart';

/// A top-level piece of the page body.
sealed class Block {
  const Block();
}

class ParagraphBlock extends Block {
  const ParagraphBlock({
    required this.props,
    required this.inlines,
    this.styleId,
    this.label,
    this.labelProps = const RunProps(),
    this.markProps = const RunProps(),
  });

  /// Fully resolved formatting (style chain + direct).
  final ParaProps props;
  final List<Inline> inlines;
  final String? styleId;

  /// List bullet / number text such as "1." or a bullet, or null.
  final String? label;
  final RunProps labelProps;

  /// Formatting of the paragraph mark (gives an empty paragraph its height).
  final RunProps markProps;
}

class TableBlock extends Block {
  const TableBlock({
    required this.columns,
    required this.rows,
    required this.borders,
    required this.cellMargins,
    this.indent = 0,
    this.align = 'left',
    this.declaredWidth,
  });

  /// Column widths in points.
  final List<double> columns;
  final List<TableRow> rows;
  final TableBorders borders;

  /// Default cell padding: left, top, right, bottom in points.
  final List<double> cellMargins;
  final double indent;
  final String align;
  final double? declaredWidth;
}

class TableBorders {
  const TableBorders({this.top, this.left, this.bottom, this.right, this.insideH, this.insideV});

  final DocxBorder? top, left, bottom, right, insideH, insideV;
}

class TableRow {
  const TableRow({required this.cells, this.height, this.exactHeight = false, this.isHeader = false});

  final List<TableCell> cells;
  final double? height;
  final bool exactHeight;
  final bool isHeader;
}

class TableCell {
  const TableCell({
    required this.blocks,
    required this.colStart,
    required this.span,
    this.vMerge,
    this.shade,
    this.borderTop,
    this.borderLeft,
    this.borderBottom,
    this.borderRight,
    this.margins,
    this.vAlign = 'top',
  });

  final List<Block> blocks;

  /// First grid column and number of columns covered.
  final int colStart, span;

  /// "restart" starts a vertical merge, "continue" is covered by the cell above.
  final String? vMerge;
  final int? shade;
  final DocxBorder? borderTop, borderLeft, borderBottom, borderRight;
  final List<double>? margins;
  final String vAlign;
}
