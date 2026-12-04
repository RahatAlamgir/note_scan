import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Loading indicator drawn like the NoteScan app icon: an amber tile with a
/// document and scanner corners. A light beam sweeps down the page and the text
/// lines turn dark as it passes, like the page is being scanned.
class ScanLoader extends StatefulWidget {
  const ScanLoader({super.key, this.size = 96});

  final double size;

  @override
  State<ScanLoader> createState() => _ScanLoaderState();
}

class _ScanLoaderState extends State<ScanLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(size: Size.square(widget.size), painter: _ScanPainter(_c.value)),
      ),
    );
  }
}

/// Draws the icon on a 96 x 96 grid; [t] is the position in the loop (0..1).
class _ScanPainter extends CustomPainter {
  _ScanPainter(this.t);

  final double t;

  static const _ink = Color(0xFF1F1300);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 96, size.height / 96);

    // Tile.
    final tile = RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 96, 96), const Radius.circular(22));
    canvas.drawRRect(tile, Paint()..color = AppColors.primary);

    // Corner brackets breathe in and out a little.
    final breathe = math.sin(t * 2 * math.pi) * 1.2;
    final bracket = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const a = 15.0, b = 81.0, len = 13.0;
    for (final sx in [-1, 1]) {
      for (final sy in [-1, 1]) {
        final x = sx < 0 ? a + breathe : b - breathe;
        final y = sy < 0 ? a + breathe : b - breathe;
        final p = Path()
          ..moveTo(x, y - sy * len)
          ..lineTo(x, y)
          ..lineTo(x - sx * len, y);
        canvas.drawPath(p, bracket);
      }
    }

    // Page with a folded corner.
    const left = 30.0, right = 66.0, top = 23.0, bottom = 73.0, fold = 11.0;
    final page = Path()
      ..moveTo(left, top)
      ..lineTo(right - fold, top)
      ..lineTo(right, top + fold)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawShadow(page, const Color(0x55000000), 2, false);
    canvas.drawPath(page, Paint()..color = Colors.white);
    final foldPath = Path()
      ..moveTo(right - fold, top)
      ..lineTo(right - fold, top + fold)
      ..lineTo(right, top + fold)
      ..close();
    canvas.drawPath(foldPath, Paint()..color = AppColors.primaryContainer);

    // The beam moves from the top to the bottom of the page (eased), then restarts.
    final travel = Curves.easeInOut.transform(t);
    final beamY = top + 4 + travel * (bottom - top - 8);

    // Text lines: grey until the beam has passed, then dark.
    const lines = [(y: 40.0, w: 24.0), (y: 49.0, w: 24.0), (y: 58.0, w: 15.0)];
    for (final l in lines) {
      final done = beamY > l.y + 1;
      final paint = Paint()..color = Color.lerp(const Color(0xFFD8D2C6), _ink, done ? 1 : 0)!;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(36, l.y - 1.6, l.w, 3.2), const Radius.circular(1.6)), paint);
    }

    // Beam: a soft glow with a bright line, a little wider than the page.
    final glow = Rect.fromLTRB(left - 7, beamY - 9, right + 7, beamY + 9);
    canvas.drawRect(
      glow,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00FFFFFF), Color(0x99FFE0A3), Color(0x00FFFFFF)],
        ).createShader(glow),
    );
    canvas.drawLine(
      Offset(left - 7, beamY),
      Offset(right + 7, beamY),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(left - 7, beamY + 1.6),
      Offset(right + 7, beamY + 1.6),
      Paint()
        ..color = AppColors.accent
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.t != t;
}
