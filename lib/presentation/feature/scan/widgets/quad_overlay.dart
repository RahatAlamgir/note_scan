import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/entities/crop_quad.dart';

/// Amber page outline with corner dots drawn over the live preview.
///
/// New corners arrive a few times a second; the outline slides to them
/// (instead of jumping) so it looks smooth at the screen's full frame rate.
class QuadOverlay extends StatefulWidget {
  const QuadOverlay({super.key, required this.quad});

  final CropQuad? quad;

  static const Color amber = Color(0xFFFFB300);

  @override
  State<QuadOverlay> createState() => _QuadOverlayState();
}

class _QuadOverlayState extends State<QuadOverlay> with SingleTickerProviderStateMixin {
  /// How fast the outline catches up (seconds for about 63% of the way).
  static const double _tau = 0.07;

  late final Ticker _ticker = createTicker(_tick);
  List<double>? _shown;
  List<double>? _target;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _target = _values(widget.quad);
    _shown = _target;
  }

  @override
  void didUpdateWidget(QuadOverlay old) {
    super.didUpdateWidget(old);
    final next = _values(widget.quad);
    _target = next;
    if (next == null) {
      _shown = null;
      _ticker.stop();
    } else if (_shown == null) {
      _shown = next; // a page just appeared: show it where it is
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final shown = _shown, target = _target;
    if (shown == null || target == null) {
      _ticker.stop();
      return;
    }
    final dt = _last == Duration.zero ? 0.016 : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final a = 1 - math.exp(-dt / _tau);
    var far = 0.0;
    final next = List<double>.generate(8, (i) {
      final v = shown[i] + (target[i] - shown[i]) * a;
      far = math.max(far, (target[i] - v).abs());
      return v;
    });
    setState(() => _shown = far < 0.0015 ? target : next);
    if (far < 0.0015) _ticker.stop();
  }

  static List<double>? _values(CropQuad? q) =>
      q == null ? null : [q.topLeft.x, q.topLeft.y, q.topRight.x, q.topRight.y, q.bottomRight.x, q.bottomRight.y, q.bottomLeft.x, q.bottomLeft.y];

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _shown;
    if (v == null) return const SizedBox.expand();
    return IgnorePointer(
      child: CustomPaint(painter: _QuadPainter(v), size: Size.infinite),
    );
  }
}

class _QuadPainter extends CustomPainter {
  _QuadPainter(this.v);

  final List<double> v;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = [for (var i = 0; i < 8; i += 2) Offset(v[i] * size.width, v[i + 1] * size.height)];
    final path = Path()..addPolygon(pts, true);
    canvas.drawPath(path, Paint()..color = const Color(0x1AFFA000));
    canvas.drawPath(
      path,
      Paint()
        ..color = QuadOverlay.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    final dot = Paint()..color = QuadOverlay.amber;
    for (final p in pts) {
      canvas.drawCircle(p, 8, dot);
    }
  }

  @override
  bool shouldRepaint(_QuadPainter old) => true;
}
