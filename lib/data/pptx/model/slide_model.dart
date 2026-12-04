import 'dart:typed_data';

import '../../docx/model/blocks.dart';

/// A colour fill or a picture or a gradient behind a shape / slide.
sealed class SlideFill {
  const SlideFill();
}

class SolidFill extends SlideFill {
  const SolidFill(this.color);

  /// ARGB (alpha for see-through fills).
  final int color;
}

class GradientFill extends SlideFill {
  const GradientFill(
    this.stops,
    this.positions, {
    this.angle = 90,
    this.radial = false,
  });

  final List<int> stops;

  /// 0..1 along the gradient, same length as [stops].
  final List<double> positions;

  /// Degrees, clockwise from "left to right" (0) as in DrawingML.
  final double angle;
  final bool radial;
}

class PictureFill extends SlideFill {
  const PictureFill(this.bytes, {this.crop});

  final Uint8List bytes;
  final List<double>? crop;
}

/// Outline of a shape.
class SlideStroke {
  const SlideStroke({
    required this.color,
    required this.width,
    this.dash = 'solid',
  });

  final int color;
  final double width;

  /// "solid", "dash", "dot" ...
  final String dash;
}

/// A step of a free-form outline (custGeom), in the shape's own coordinates.
class PathStep {
  const PathStep(this.op, this.points);

  /// "M", "L", "C", "Q", "Z".
  final String op;
  final List<double> points;
}

class Geometry {
  const Geometry(
    this.preset, {
    this.paths = const [],
    this.pathWidth = 1,
    this.pathHeight = 1,
    this.adjust = const {},
  });

  /// Preset name ("rect", "roundRect", "ellipse" ...) or "custom".
  final String preset;
  final List<List<PathStep>> paths;
  final double pathWidth, pathHeight;

  /// Adjust values (e.g. corner size), raw numbers from the file.
  final Map<String, double> adjust;
}

/// Something drawn on a slide.
sealed class SlideNode {
  const SlideNode(
    this.x,
    this.y,
    this.w,
    this.h, {
    this.rotation = 0,
    this.flipH = false,
    this.flipV = false,
  });

  /// Position and size in points.
  final double x, y, w, h;

  /// Clockwise degrees.
  final double rotation;
  final bool flipH, flipV;
}

class ShapeNode extends SlideNode {
  const ShapeNode(
    super.x,
    super.y,
    super.w,
    super.h, {
    super.rotation,
    super.flipH,
    super.flipV,
    required this.geometry,
    this.fill,
    this.stroke,
    this.text = const [],
    this.insets = const [7.2, 3.6, 7.2, 3.6],
    this.anchor = 't',
    this.wrap = true,
  });

  final Geometry geometry;
  final SlideFill? fill;
  final SlideStroke? stroke;

  /// Paragraphs (reuses the Word model so the same layout code draws them).
  final List<Block> text;

  /// left, top, right, bottom padding in points.
  final List<double> insets;

  /// "t", "ctr", "b".
  final String anchor;
  final bool wrap;
}

class PictureNode extends SlideNode {
  const PictureNode(
    super.x,
    super.y,
    super.w,
    super.h, {
    super.rotation,
    super.flipH,
    super.flipV,
    required this.bytes,
    this.crop,
    this.geometry = 'rect',
    this.stroke,
  });

  final Uint8List bytes;

  /// Fractions cut off: left, top, right, bottom.
  final List<double>? crop;
  final String geometry;
  final SlideStroke? stroke;
}

class TableNode extends SlideNode {
  const TableNode(super.x, super.y, super.w, super.h, {required this.table});

  final TableBlock table;
}

class LineNode extends SlideNode {
  const LineNode(
    super.x,
    super.y,
    super.w,
    super.h, {
    super.rotation,
    super.flipH,
    super.flipV,
    required this.stroke,
  });

  final SlideStroke stroke;
}

class SlideModel {
  const SlideModel({
    required this.number,
    this.background,
    required this.nodes,
  });

  /// 1-based position in the show.
  final int number;
  final SlideFill? background;

  /// Drawn in order: master shapes, layout shapes, then the slide's own.
  final List<SlideNode> nodes;
}

class Presentation {
  const Presentation({
    required this.width,
    required this.height,
    required this.slides,
  });

  /// Slide size in points.
  final double width, height;
  final List<SlideModel> slides;
}
