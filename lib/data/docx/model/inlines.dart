import 'dart:typed_data';

import 'blocks.dart';
import 'run_props.dart';

/// Something inside a paragraph, in reading order.
sealed class Inline {
  const Inline();
}

/// Text with one formatting.
class TextInline extends Inline {
  const TextInline(this.text, this.props);

  final String text;
  final RunProps props;
}

/// A tab character.
class TabInline extends Inline {
  const TabInline(this.props);

  final RunProps props;
}

/// Line break, or page break when [page] is true.
class BreakInline extends Inline {
  const BreakInline({this.page = false, this.props = const RunProps()});

  final bool page;
  final RunProps props;
}

/// A picture placed in the text line.
class ImageInline extends Inline {
  const ImageInline({required this.bytes, required this.width, required this.height, this.crop});

  /// PNG / JPEG / GIF / WebP data.
  final Uint8List bytes;

  /// Size in points.
  final double width, height;

  /// Fractions cut off (left, top, right, bottom) or null.
  final List<double>? crop;
}

/// A page-number field; "PAGE" or "NUMPAGES".
class FieldInline extends Inline {
  const FieldInline(this.kind, this.props);

  final String kind;
  final RunProps props;
}

/// A picture that does not take room in the text (behind or in front of it),
/// positioned from the page, margin or paragraph.
class FloatingImage extends Inline {
  const FloatingImage({
    required this.bytes,
    required this.width,
    required this.height,
    this.hRelative = 'column',
    this.hOffset = 0,
    this.hAlign,
    this.vRelative = 'paragraph',
    this.vOffset = 0,
    this.vAlign,
    this.behind = true,
    this.crop,
  });

  final Uint8List bytes;
  final double width, height;

  /// "page", "margin", "column", "character" / "paragraph", "line".
  final String hRelative, vRelative;
  final double hOffset, vOffset;

  /// "left", "center", "right" / "top", "center", "bottom" or null.
  final String? hAlign, vAlign;
  final bool behind;
  final List<double>? crop;
}

/// A drawn shape (rectangle, rounded box, ellipse, line) that may hold text.
/// It does not take room in the text; it is placed like a [FloatingImage].
class ShapeInline extends Inline {
  const ShapeInline({
    required this.width,
    required this.height,
    required this.geometry,
    this.fill,
    this.lineColor,
    this.lineWidth = 0,
    this.blocks = const [],
    this.insets = const [7.2, 3.6, 7.2, 3.6],
    this.textAnchor = 't',
    this.hRelative = 'column',
    this.hOffset = 0,
    this.hAlign,
    this.vRelative = 'paragraph',
    this.vOffset = 0,
    this.vAlign,
    this.behind = false,
  });

  final double width, height;

  /// "rect", "roundRect", "ellipse" or "line".
  final String geometry;

  /// ARGB, or null for no fill / no outline.
  final int? fill, lineColor;
  final double lineWidth;

  /// Text inside the shape.
  final List<Block> blocks;

  /// Text padding: left, top, right, bottom in points.
  final List<double> insets;

  /// "t", "ctr" or "b".
  final String textAnchor;
  final String hRelative, vRelative;
  final double hOffset, vOffset;
  final String? hAlign, vAlign;
  final bool behind;
}
