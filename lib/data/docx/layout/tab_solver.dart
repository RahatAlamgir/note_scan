import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../model/para_props.dart';
import 'segments.dart';

/// A run of paragraph pieces drawn by one [TextPainter] starting [originX]
/// points from the margin. Finds the widths of tabs by laying out repeatedly.
class ParagraphFlow {
  ParagraphFlow(this.segs, this.originX, this.width, this.align, this.strut) {
    painter = _make();
  }

  final List<Seg> segs;
  final double originX, width;
  final TextAlign align;
  final StrutStyle? strut;
  late TextPainter painter;

  List<PlaceSeg> get places => [for (final s in segs) if (s is PlaceSeg) s];

  TextPainter _make([List<Seg>? use, double? w, TextAlign? a]) {
    final list = use ?? segs;
    final spans = <InlineSpan>[];
    final dims = <PlaceholderDimensions>[];
    for (final s in list) {
      switch (s) {
        case TextSeg():
          spans.add(TextSpan(text: s.text, style: s.style));
        case PlaceSeg():
          spans.add(const WidgetSpan(child: SizedBox.shrink(), alignment: ui.PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic));
          dims.add(PlaceholderDimensions(
            size: Size(s.width, s.height),
            alignment: ui.PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            baselineOffset: s.baselineOffset,
          ));
      }
    }
    final tp = TextPainter(
      text: TextSpan(children: spans),
      textDirection: ui.TextDirection.ltr,
      textAlign: a ?? align,
      strutStyle: use == null ? strut : null,
    )..setPlaceholderDimensions(dims);
    if (w == null) {
      tp.layout(minWidth: width, maxWidth: width);
    } else {
      tp.layout();
    }
    return tp;
  }

  /// Sets the width of every tab so text lines up with the tab stops.
  void solve(List<TabStop> stops, double defaultTab) {
    final tabIdx = <int>[];
    var k = 0;
    for (final s in segs) {
      if (s is PlaceSeg) {
        if (s.kind == PlaceKind.tab) tabIdx.add(k);
        k++;
      }
    }
    if (tabIdx.isEmpty) return;
    for (var pass = 0; pass < 5; pass++) {
      final boxes = (painter.inlinePlaceholderBoxes ?? const <TextBox>[]);
      var changed = false;
      final ps = places;
      for (final t in tabIdx) {
        if (t >= boxes.length) continue;
        final tab = ps[t];
        final x = originX + boxes[t].left;
        final r = _tabWidth(x, t, stops, defaultTab);
        tab.leader = r.leader;
        if ((r.width - tab.width).abs() > 0.05) {
          tab.width = r.width;
          changed = true;
        }
      }
      painter.dispose();
      painter = _make();
      if (!changed) break;
    }
  }

  ({double width, String leader}) _tabWidth(double x, int placeIndex, List<TabStop> stops, double defaultTab) {
    var from = x;
    for (var attempt = 0; attempt < 4; attempt++) {
      final stop = _nextStop(from, stops, defaultTab);
      final follow = (stop.kind == 'left') ? 0.0 : _followWidth(placeIndex);
      final room = switch (stop.kind) {
        'right' || 'decimal' => stop.pos - x - follow,
        'center' => stop.pos - x - follow / 2,
        _ => stop.pos - x,
      };
      if (room >= 0.5) return (width: math.min(room, math.max(0.0, originX + width - x)), leader: stop.leader);
      from = stop.pos;
    }
    return (width: 0, leader: 'none');
  }

  TabStop _nextStop(double x, List<TabStop> stops, double defaultTab) {
    for (final s in stops) {
      if (s.pos > x + 0.5) return s;
    }
    final k = (x / defaultTab).floor() + 1;
    return TabStop(k * defaultTab, 'left', 'none');
  }

  /// Width of the text after place [placeIndex] up to the next tab or line break.
  double _followWidth(int placeIndex) {
    var k = -1;
    var started = false;
    final follow = <Seg>[];
    for (final s in segs) {
      if (s is PlaceSeg) {
        k++;
        if (k == placeIndex) {
          started = true;
          continue;
        }
        if (started && s.kind == PlaceKind.tab) break;
      }
      if (!started) continue;
      if (s is TextSeg && s.text.contains('\n')) {
        follow.add(TextSeg(s.text.split('\n').first, s.style));
        break;
      }
      follow.add(s);
    }
    if (follow.isEmpty) return 0;
    final tp = _make(follow, 1, TextAlign.left);
    final w = tp.width;
    tp.dispose();
    return w;
  }

  /// Draws tab leaders, pictures and raised text that sit inside the lines
  /// between [fromY] and [toY] (painter coordinates).
  void paintPlaces(Canvas canvas, double dx, double dy, double fromY, double toY) {
    final boxes = (painter.inlinePlaceholderBoxes ?? const <TextBox>[]);
    final ps = places;
    for (var i = 0; i < ps.length && i < boxes.length; i++) {
      final p = ps[i];
      final b = boxes[i];
      final mid = (b.top + b.bottom) / 2;
      if (mid < fromY - 0.5 || mid > toY + 0.5) continue;
      final rect = Rect.fromLTRB(b.left + dx, b.top + dy, b.right + dx, b.bottom + dy);
      switch (p.kind) {
        case PlaceKind.image:
          _paintImage(canvas, p, rect);
        case PlaceKind.raised:
          final tp = TextPainter(text: TextSpan(text: p.text, style: p.style), textDirection: ui.TextDirection.ltr)..layout();
          tp.paint(canvas, rect.topLeft);
          tp.dispose();
        case PlaceKind.tab:
          if (p.leader != 'none' && p.style != null && rect.width > 2) _paintLeader(canvas, p, rect);
      }
    }
  }

  void _paintImage(Canvas canvas, PlaceSeg p, Rect rect) {
    final img = p.image;
    if (img == null) return;
    var src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
    final c = p.crop;
    if (c != null) {
      src = Rect.fromLTRB(src.width * c[0], src.height * c[1], src.width * (1 - c[2]), src.height * (1 - c[3]));
    }
    canvas.drawImageRect(img, src, rect, Paint()..filterQuality = FilterQuality.medium);
  }

  void _paintLeader(Canvas canvas, PlaceSeg p, Rect rect) {
    final ch = switch (p.leader) { 'dot' => '.', 'hyphen' => '-', 'underscore' => '_', 'middleDot' => '·', _ => '.' };
    final one = TextPainter(text: TextSpan(text: ch, style: p.style), textDirection: ui.TextDirection.ltr)..layout();
    final n = (rect.width / one.width).floor();
    if (n > 0) {
      final tp = TextPainter(text: TextSpan(text: ch * n, style: p.style), textDirection: ui.TextDirection.ltr)..layout();
      final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      tp.paint(canvas, Offset(rect.right - tp.width, rect.top - baseline));
      tp.dispose();
    }
    one.dispose();
  }
}
