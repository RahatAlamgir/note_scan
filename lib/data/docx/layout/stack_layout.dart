import 'dart:math' as math;

import '../model/blocks.dart';
import 'laid_block.dart';
import 'laid_table.dart';
import 'layout_env.dart';

/// Lays blocks out one under the other in [width] points (no page breaks).
/// Space between paragraphs is the larger of space-after and space-before.
LaidStack layoutBlocks(List<Block> blocks, double width, LayoutEnv env) {
  final children = <({Laid laid, double y})>[];
  var y = 0.0;
  var prevAfter = 0.0;
  String? prevStyle;
  var prevContextual = false;
  for (final b in blocks) {
    switch (b) {
      case ParagraphBlock():
        final laid = LaidPara(env.paragraph(b, width), width);
        final pr = laid.props;
        final same = prevContextual && pr.contextual && prevStyle == pr.style;
        final gap = same ? 0.0 : math.max(prevAfter, pr.before);
        y += gap;
        children.add((laid: laid, y: y));
        y += laid.height;
        prevAfter = same ? 0.0 : pr.after;
        prevStyle = pr.style;
        prevContextual = pr.contextual;
      case TableBlock():
        y += prevAfter;
        final t = layoutTable(b, width, env);
        children.add((laid: t, y: y));
        y += t.height;
        prevAfter = 0;
        prevStyle = null;
        prevContextual = false;
    }
  }
  return LaidStack(children, y + prevAfter);
}
