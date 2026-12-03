import 'package:material_ui/material_ui.dart';

import '../../../../core/app_colors.dart';

/// Draws a fake camera scene with a detected document outline. Placeholder
/// until the real scanner plugin is wired in Phase 5.
class ViewfinderPainter extends CustomPainter {
  const ViewfinderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A2C1E), Color(0xFF1D1610), Color(0xFF120E0A)],
        ).createShader(rect),
    );

    // Keyboard-like stripes at the top of the scene.
    final stripe = Paint()..color = const Color(0x8CD98A24);
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 26, 70), stripe);
    }

    Offset p(double x, double y) => Offset(size.width * x, size.height * y);
    final quad = Path()
      ..moveTo(p(0.18, 0.12).dx, p(0.18, 0.12).dy)
      ..lineTo(p(0.78, 0.10).dx, p(0.78, 0.10).dy)
      ..lineTo(p(0.84, 0.86).dx, p(0.84, 0.86).dy)
      ..lineTo(p(0.10, 0.88).dx, p(0.10, 0.88).dy)
      ..close();

    canvas.drawPath(quad, Paint()..color = const Color(0xFFEDE7D6));
    canvas.save();
    canvas.clipPath(quad);
    final line = Paint()..color = const Color(0x80282828);
    for (double y = size.height * 0.2; y < size.height * 0.85; y += 30) {
      canvas.drawRect(Rect.fromLTWH(size.width * 0.16, y, size.width * 0.58, 2), line);
    }
    canvas.restore();

    canvas.drawPath(quad, Paint()..color = const Color(0x1AFFA000));
    canvas.drawPath(
      quad,
      Paint()
        ..color = AppColors.primaryDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    final dot = Paint()..color = AppColors.primaryDark;
    for (final c in [p(0.18, 0.12), p(0.78, 0.10), p(0.84, 0.86), p(0.10, 0.88)]) {
      canvas.drawCircle(c, 8, dot);
    }
  }

  @override
  bool shouldRepaint(ViewfinderPainter old) => false;
}
