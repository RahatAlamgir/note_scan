import 'dart:ui';

import '../model/blocks.dart';
import 'laid_paragraph.dart';
import 'paragraph_decor.dart';

/// Something that has a height and can draw itself at a position.
abstract class Laid {
  double get height;

  /// Draws with the top-left corner at ([x], [y]).
  void paint(Canvas canvas, double x, double y);

  void dispose();
}

/// A paragraph with its spacing.
class LaidPara implements Laid {
  LaidPara(this.laid, this.width);

  final LaidParagraph laid;

  /// Width of the area it sits in.
  final double width;

  ParagraphBlockProps get props => ParagraphBlockProps(laid.block);

  @override
  double get height => laid.height;

  @override
  void paint(Canvas canvas, double x, double y) => paintLines(canvas, x, y, 0, laid.lines.length);

  /// Draws lines [from, to) with the top of line [from] at ([x], [y]); x is the area's left edge.
  void paintLines(Canvas canvas, double x, double y, int from, int to) {
    final p = laid.block.props;
    final h = laid.heightOf(from, to);
    final box = Rect.fromLTWH(x + laid.left, y, width - laid.left - laid.right, h);
    paintParagraphDecor(canvas, p, box, top: from == 0, bottom: to >= laid.lines.length);
    laid.paint(canvas, x, y, from, to);
  }

  @override
  void dispose() => laid.dispose();
}

/// Reads the spacing numbers of a paragraph.
class ParagraphBlockProps {
  ParagraphBlockProps(this.block);

  final ParagraphBlock block;

  double get before => block.props.before ?? 0;
  double get after => block.props.after ?? 0;
  bool get keepNext => block.props.keepNext ?? false;
  bool get keepLines => block.props.keepLines ?? false;
  bool get contextual => block.props.contextual ?? false;
  String? get style => block.styleId;
}

/// Blocks stacked top to bottom (a table cell, a header, a footer).
class LaidStack implements Laid {
  LaidStack(this.children, this.height);

  final List<({Laid laid, double y})> children;

  @override
  final double height;

  @override
  void paint(Canvas canvas, double x, double y) {
    for (final c in children) {
      if (c.laid is LaidPara) {
        (c.laid as LaidPara).paint(canvas, x, y + c.y);
      } else {
        c.laid.paint(canvas, x, y + c.y);
      }
    }
  }

  @override
  void dispose() {
    for (final c in children) {
      c.laid.dispose();
    }
  }
}
