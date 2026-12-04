import 'dart:math' as math;
import 'dart:ui';

import '../model/slide_model.dart';

/// The outline of [g] fitted into a [w] x [h] box at the origin.
Path geometryPath(Geometry g, double w, double h) {
  if (g.preset == 'custom') return _custom(g, w, h);
  double adj(String name, double fallback) =>
      (g.adjust[name] ?? fallback) / 100000.0;
  final m = math.min(w, h);
  final path = Path();
  switch (g.preset) {
    case 'ellipse':
      path.addOval(Rect.fromLTWH(0, 0, w, h));
    case 'roundRect' ||
        'round1Rect' ||
        'round2SameRect' ||
        'round2DiagRect' ||
        'snipRoundRect':
      final r =
          (m *
                  adj(
                    'adj',
                    g.preset == 'roundRect' ? 16667 : 16667,
                  ).clamp(0.0, 0.5))
              .toDouble();
      path.addRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(r)),
      );
    case 'flowChartTerminator':
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, h),
          Radius.circular(m / 2),
        ),
      );
    case 'triangle':
      final x = w * adj('adj', 50000);
      path
        ..moveTo(x, 0)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
    case 'rtTriangle':
      path
        ..moveTo(0, 0)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
    case 'diamond' || 'flowChartDecision':
      path
        ..moveTo(w / 2, 0)
        ..lineTo(w, h / 2)
        ..lineTo(w / 2, h)
        ..lineTo(0, h / 2)
        ..close();
    case 'parallelogram':
      final o = m * adj('adj', 25000);
      path
        ..moveTo(o, 0)
        ..lineTo(w, 0)
        ..lineTo(w - o, h)
        ..lineTo(0, h)
        ..close();
    case 'trapezoid':
      final o = m * adj('adj', 25000);
      path
        ..moveTo(o, 0)
        ..lineTo(w - o, 0)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
    case 'pentagon' || 'regularPentagon':
      _poly(path, [
        for (var i = 0; i < 5; i++)
          Offset(
            w / 2 + w / 2 * math.sin(i * 2 * math.pi / 5),
            h / 2 - h / 2 * math.cos(i * 2 * math.pi / 5),
          ),
      ]);
    case 'hexagon':
      final o = m * adj('adj', 25000);
      _poly(path, [
        Offset(o, 0),
        Offset(w - o, 0),
        Offset(w, h / 2),
        Offset(w - o, h),
        Offset(o, h),
        Offset(0, h / 2),
      ]);
    case 'octagon':
      final o = m * adj('adj', 29289);
      _poly(path, [
        Offset(o, 0),
        Offset(w - o, 0),
        Offset(w, o),
        Offset(w, h - o),
        Offset(w - o, h),
        Offset(o, h),
        Offset(0, h - o),
        Offset(0, o),
      ]);
    case 'plus':
      final o = m * adj('adj', 25000);
      _poly(path, [
        Offset(o, 0),
        Offset(w - o, 0),
        Offset(w - o, o),
        Offset(w, o),
        Offset(w, h - o),
        Offset(w - o, h - o),
        Offset(w - o, h),
        Offset(o, h),
        Offset(o, h - o),
        Offset(0, h - o),
        Offset(0, o),
        Offset(o, o),
      ]);
    case 'homePlate':
      final o = m * adj('adj', 50000);
      _poly(path, [
        const Offset(0, 0),
        Offset(w - o, 0),
        Offset(w, h / 2),
        Offset(w - o, h),
        Offset(0, h),
      ]);
    case 'chevron':
      final o = m * adj('adj', 50000);
      _poly(path, [
        const Offset(0, 0),
        Offset(w - o, 0),
        Offset(w, h / 2),
        Offset(w - o, h),
        Offset(0, h),
        Offset(o, h / 2),
      ]);
    case 'rightArrow' || 'leftArrow':
      final head = m * adj('adj2', 50000), shaft = h * adj('adj1', 50000);
      final y0 = (h - shaft) / 2, y1 = y0 + shaft;
      final pts = [
        Offset(0, y0),
        Offset(w - head, y0),
        Offset(w - head, 0),
        Offset(w, h / 2),
        Offset(w - head, h),
        Offset(w - head, y1),
        Offset(0, y1),
      ];
      _poly(
        path,
        g.preset == 'leftArrow'
            ? [for (final p in pts) Offset(w - p.dx, p.dy)]
            : pts,
      );
    case 'upArrow' || 'downArrow':
      final head = m * adj('adj2', 50000), shaft = w * adj('adj1', 50000);
      final x0 = (w - shaft) / 2, x1 = x0 + shaft;
      final pts = [
        Offset(x0, h),
        Offset(x0, head),
        Offset(0, head),
        Offset(w / 2, 0),
        Offset(w, head),
        Offset(x1, head),
        Offset(x1, h),
      ];
      _poly(
        path,
        g.preset == 'downArrow'
            ? [for (final p in pts) Offset(p.dx, h - p.dy)]
            : pts,
      );
    case 'star5':
      final pts = <Offset>[];
      for (var i = 0; i < 10; i++) {
        final r = i.isEven ? 1.0 : 0.382;
        final a = -math.pi / 2 + i * math.pi / 5;
        pts.add(
          Offset(
            w / 2 + w / 2 * r * math.cos(a),
            h / 2 + h / 2 * r * math.sin(a),
          ),
        );
      }
      _poly(path, pts);
    case 'line' || 'straightConnector1':
      path
        ..moveTo(0, 0)
        ..lineTo(w, h);
    default:
      path.addRect(Rect.fromLTWH(0, 0, w, h));
  }
  return path;
}

void _poly(Path path, List<Offset> pts) {
  path.moveTo(pts.first.dx, pts.first.dy);
  for (final p in pts.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  path.close();
}

Path _custom(Geometry g, double w, double h) {
  final sx = g.pathWidth == 0 ? 1.0 : w / g.pathWidth,
      sy = g.pathHeight == 0 ? 1.0 : h / g.pathHeight;
  final path = Path();
  for (final steps in g.paths) {
    for (final s in steps) {
      final p = s.points;
      switch (s.op) {
        case 'M' when p.length >= 2:
          path.moveTo(p[0] * sx, p[1] * sy);
        case 'L' when p.length >= 2:
          path.lineTo(p[0] * sx, p[1] * sy);
        case 'C' when p.length >= 6:
          path.cubicTo(
            p[0] * sx,
            p[1] * sy,
            p[2] * sx,
            p[3] * sy,
            p[4] * sx,
            p[5] * sy,
          );
        case 'Q' when p.length >= 4:
          path.quadraticBezierTo(p[0] * sx, p[1] * sy, p[2] * sx, p[3] * sy);
        case 'Z':
          path.close();
      }
    }
  }
  return path;
}

/// [path] cut into dashes: [on] / [off] lengths in points.
Path dashed(Path path, double on, double off) {
  final out = Path();
  for (final metric in path.computeMetrics()) {
    var d = 0.0;
    while (d < metric.length) {
      out.addPath(
        metric.extractPath(d, math.min(d + on, metric.length)),
        Offset.zero,
      );
      d += on + off;
    }
  }
  return out;
}
