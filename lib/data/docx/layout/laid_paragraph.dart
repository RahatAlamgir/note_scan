import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';

import '../model/blocks.dart';
import '../model/para_props.dart';
import 'segments.dart';
import 'tab_solver.dart';

/// One line of a laid-out paragraph, ready to be drawn alone (so a paragraph
/// can be cut between pages).
class LaidLine {
  LaidLine(this.flow, this.indexInFlow, this.top, this.height, this.yInParagraph);

  final ParagraphFlow flow;
  final int indexInFlow;

  /// Top and height inside the flow's painter.
  final double top, height;

  /// Top of the line measured from the top of the paragraph.
  final double yInParagraph;
}

/// A paragraph laid out in lines at a given width.
class LaidParagraph {
  LaidParagraph(this.block, this.lines, this.flows, this.left, this.right, this.width);

  final ParagraphBlock block;
  final List<LaidLine> lines;
  final List<ParagraphFlow> flows;

  /// Indents in points and the width of the area the paragraph sits in.
  final double left, right, width;

  double get height => lines.isEmpty ? 0 : lines.last.yInParagraph + lines.last.height;

  /// Height of lines [from, to).
  double heightOf(int from, int to) {
    if (to <= from) return 0;
    final end = to >= lines.length ? height : lines[to].yInParagraph;
    return end - lines[from].yInParagraph;
  }

  /// Draws lines [from, to) with the top of line [from] at ([x], [y]); [x] is
  /// the left edge of the text area (the paragraph indents are added here).
  void paint(Canvas canvas, double x, double y, int from, int to) {
    for (var i = from; i < to && i < lines.length; i++) {
      final l = lines[i];
      final top = y + (l.yInParagraph - lines[from].yInParagraph);
      final f = l.flow;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(x - 2, top - 1, width + 4, l.height + 2));
      final dx = x + f.originX;
      final dy = top - l.top;
      f.painter.paint(canvas, Offset(dx, dy));
      f.paintPlaces(canvas, dx, dy, l.top, l.top + l.height);
      canvas.restore();
    }
  }

  void dispose() {
    for (final f in flows) {
      f.painter.dispose();
    }
  }
}

/// Lays out [block]. [width] is the width of the area between the margins (or cell).
LaidParagraph layoutParagraph(
  ParagraphBlock block, {
  required double width,
  required SegBuilder builder,
  double defaultTab = 36,
}) {
  final p = block.props;
  final left = p.left ?? 0, right = p.right ?? 0, first = p.firstLine ?? 0;
  final segs = builder.build(block);
  final align = _align(p.align);
  final strut = _strut(p);
  final stops = stopsOf(p);
  final fullWidth = math.max(20.0, width - left - right);

  ParagraphFlow? flowA;
  final flows = <ParagraphFlow>[];
  if (first != 0) {
    final x0 = math.max(0.0, left + first);
    final w1 = math.max(20.0, width - right - x0);
    flowA = ParagraphFlow(segs, x0, w1, align, strut)..solve(stops, defaultTab);
    final metrics = flowA.painter.computeLineMetrics();
    if (metrics.length > 1) {
      final b = flowA.painter.getLineBoundary(const TextPosition(offset: 0)).end;
      final rest = sliceSegs(segs, b);
      final flowB = ParagraphFlow(rest, left, fullWidth, align, strut)..solve(stops, defaultTab);
      flows
        ..add(flowA)
        ..add(flowB);
      return _compose(block, flows, flowA, flowB, left, right, width);
    }
    flows.add(flowA);
    return _compose(block, flows, flowA, null, left, right, width);
  }
  final flow = ParagraphFlow(segs, left, fullWidth, align, strut)..solve(stops, defaultTab);
  flows.add(flow);
  return _compose(block, flows, flow, null, left, right, width, wholeFirst: true);
}

LaidParagraph _compose(
  ParagraphBlock block,
  List<ParagraphFlow> flows,
  ParagraphFlow a,
  ParagraphFlow? b,
  double left,
  double right,
  double width, {
  bool wholeFirst = false,
}) {
  final lines = <LaidLine>[];
  var y = 0.0;
  void add(ParagraphFlow f, {int? only}) {
    final ms = f.painter.computeLineMetrics();
    var top = 0.0;
    for (var i = 0; i < ms.length; i++) {
      // With a fixed line pitch (exact / at least) the reported heights are those of the
      // letters only, so the real line height is the distance between baselines.
      final h = f.strut == null ? ms[i].height : (i + 1 < ms.length ? ms[i + 1].baseline - ms[i].baseline : f.painter.height - top);
      if (only == null || only == i) {
        lines.add(LaidLine(f, i, top, h, y));
        y += h;
      }
      top += h;
    }
  }

  if (b != null) {
    add(a, only: 0);
    add(b);
  } else {
    add(a);
  }
  if (lines.isEmpty) {
    lines.add(LaidLine(a, 0, 0, a.painter.height, 0));
  }
  return LaidParagraph(block, lines, flows, left, right, width);
}

TextAlign _align(String? a) => switch (a) {
      'center' => TextAlign.center,
      'right' => TextAlign.right,
      'both' => TextAlign.justify,
      _ => TextAlign.left,
    };

StrutStyle? _strut(ParaProps p) {
  final line = p.line;
  if (line == null) return null;
  switch (p.lineRule) {
    case 'exact':
      return StrutStyle(fontSize: line, height: 1.0, forceStrutHeight: true, leadingDistribution: ui.TextLeadingDistribution.even);
    case 'atLeast':
      return StrutStyle(fontSize: line, height: 1.0, leadingDistribution: ui.TextLeadingDistribution.even);
  }
  return null;
}

/// The pieces from text offset [from] on; spaces at the cut are dropped.
List<Seg> sliceSegs(List<Seg> segs, int from) {
  final out = <Seg>[];
  var pos = 0;
  var skipping = true;
  for (final s in segs) {
    final end = pos + s.length;
    if (end <= from) {
      pos = end;
      continue;
    }
    if (s is TextSeg) {
      var t = pos >= from ? s.text : s.text.substring(from - pos);
      if (skipping) t = t.replaceFirst(RegExp(r'^ +'), '');
      if (t.isNotEmpty) {
        skipping = false;
        out.add(TextSeg(t, s.style));
      }
    } else {
      skipping = false;
      out.add(s);
    }
    pos = end;
  }
  if (out.isEmpty) {
    final last = segs.whereType<TextSeg>().lastOrNull;
    out.add(TextSeg(' ', last?.style ?? const TextStyle(fontSize: 11)));
  }
  return out;
}
