/// Character formatting of a piece of text. Every field is nullable so a
/// style, its parent and the direct formatting can be layered with [merge].
class RunProps {
  const RunProps({
    this.font,
    this.size,
    this.bold,
    this.italic,
    this.underline,
    this.strike,
    this.color,
    this.highlight,
    this.shade,
    this.vertAlign,
    this.caps,
    this.smallCaps,
    this.hidden,
    this.spacing,
  });

  /// Font name as written in the file (mapped to a bundled font when drawn).
  final String? font;

  /// Size in points.
  final double? size;
  final bool? bold, italic, strike, caps, smallCaps, hidden;

  /// "single", "double", "none", ...
  final String? underline;

  /// ARGB colour; null = automatic (black).
  final int? color;
  final int? highlight;

  /// Background colour behind the text (run shading).
  final int? shade;

  /// 1 = superscript, -1 = subscript, 0 = normal.
  final int? vertAlign;

  /// Extra letter spacing in points.
  final double? spacing;

  /// This with every field that [over] sets replaced by [over]'s value.
  RunProps merge(RunProps? over) {
    if (over == null) return this;
    return RunProps(
      font: over.font ?? font,
      size: over.size ?? size,
      bold: over.bold ?? bold,
      italic: over.italic ?? italic,
      underline: over.underline ?? underline,
      strike: over.strike ?? strike,
      color: over.color ?? color,
      highlight: over.highlight ?? highlight,
      shade: over.shade ?? shade,
      vertAlign: over.vertAlign ?? vertAlign,
      caps: over.caps ?? caps,
      smallCaps: over.smallCaps ?? smallCaps,
      hidden: over.hidden ?? hidden,
      spacing: over.spacing ?? spacing,
    );
  }
}
