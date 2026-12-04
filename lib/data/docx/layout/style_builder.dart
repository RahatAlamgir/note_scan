import 'package:flutter/painting.dart';

import '../model/run_props.dart';
import 'font_map.dart';

/// How a run of text is drawn.
class RunLook {
  const RunLook(this.style, this.lineRatio, this.size, this.small);

  final TextStyle style;
  final double lineRatio;

  /// Font size in points (before any sub/superscript shrink).
  final double size;

  /// Superscript (1) / subscript (-1) text is drawn smaller and raised.
  final int small;
}

/// Turns resolved run properties into a Flutter [TextStyle].
/// [lineMultiple] scales the line height (Word "multiple" line spacing).
RunLook buildLook(RunProps p, {double lineMultiple = 1.0, double sizeScale = 1.0}) {
  final choice = mapFont(p.font);
  final baseSize = p.size ?? 11.0;
  final shrink = (p.vertAlign ?? 0) != 0 ? 0.65 : 1.0;
  final size = baseSize * shrink * sizeScale;
  final underline = p.underline;
  final decorations = <TextDecoration>[
    if (underline != null && underline != 'none') TextDecoration.underline,
    if (p.strike ?? false) TextDecoration.lineThrough,
  ];
  final style = TextStyle(
    fontFamily: choice.family,
    fontSize: size,
    fontWeight: (p.bold ?? false) ? FontWeight.w700 : FontWeight.w400,
    fontStyle: (p.italic ?? false) ? FontStyle.italic : FontStyle.normal,
    color: Color(p.color ?? 0xFF000000),
    decoration: decorations.isEmpty ? TextDecoration.none : TextDecoration.combine(decorations),
    decorationStyle: _lineStyle(underline),
    decorationColor: Color(p.color ?? 0xFF000000),
    decorationThickness: 1.0,
    backgroundColor: p.highlight != null ? Color(p.highlight!) : (p.shade != null ? Color(p.shade!) : null),
    letterSpacing: p.spacing,
    height: choice.lineRatio * lineMultiple,
    leadingDistribution: TextLeadingDistribution.even,
    package: null,
  );
  return RunLook(style, choice.lineRatio, baseSize, p.vertAlign ?? 0);
}

TextDecorationStyle _lineStyle(String? u) {
  switch (u) {
    case 'double':
      return TextDecorationStyle.double;
    case 'dotted' || 'dottedHeavy':
      return TextDecorationStyle.dotted;
    case 'dash' || 'dashedHeavy' || 'dashLong' || 'dashDotHeavy' || 'dotDash' || 'dotDotDash':
      return TextDecorationStyle.dashed;
    case 'wave' || 'wavyHeavy' || 'wavyDouble':
      return TextDecorationStyle.wavy;
    default:
      return TextDecorationStyle.solid;
  }
}
