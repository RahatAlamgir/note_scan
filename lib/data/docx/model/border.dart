/// One line of a border (paragraph or table).
class DocxBorder {
  const DocxBorder({required this.width, this.color, this.style = 'single', this.space = 0});

  /// Thickness in points.
  final double width;

  /// ARGB colour; null = automatic (black).
  final int? color;

  /// "single", "double", "dashed", "dotted", "nil" ...
  final String style;

  /// Gap between border and content in points.
  final double space;

  bool get visible => style != 'nil' && style != 'none' && width > 0;
}
