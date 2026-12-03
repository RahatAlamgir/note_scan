import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_colors.dart';
import '../../../core/page_thumbnail.dart';
import '../controller/editor_controller.dart';

/// Page with a darkened outside area, the crop quad and four draggable corner
/// handles. Fills its parent.
class CropOverlay extends ConsumerWidget {
  const CropOverlay({super.key});

  static const double _handle = 44;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final corners = ref.watch(editorControllerProvider.select((s) => s.corners));
    final c = ref.read(editorControllerProvider.notifier);
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        Offset px(Offset n) => Offset(n.dx * size.width, n.dy * size.height);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(child: PageThumbnail(radius: 6, shadow: true, bordered: false)),
            Positioned.fill(child: CustomPaint(painter: _CropPainter(corners: corners))),
            for (var i = 0; i < corners.length; i++)
              Positioned(
                left: px(corners[i]).dx - _handle / 2,
                top: px(corners[i]).dy - _handle / 2,
                width: _handle,
                height: _handle,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) {
                    final p = px(corners[i]) + d.delta;
                    c.moveCorner(i, Offset(p.dx / size.width, p.dy / size.height));
                  },
                  child: Center(
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.onCamera, width: 3),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter({required this.corners});

  final CropCorners corners;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = [for (final c in corners) Offset(c.dx * size.width, c.dy * size.height)];
    final quad = Path()..addPolygon(pts, true);
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPath(quad, Offset.zero);
    canvas.drawPath(outside, Paint()..color = const Color(0x73000000));
    canvas.drawPath(
      quad,
      Paint()
        ..color = AppColors.primaryDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    final grid = Paint()
      ..color = const Color(0x73FFFFFF)
      ..strokeWidth = 1;
    for (final t in [1 / 3, 2 / 3]) {
      canvas.drawLine(Offset.lerp(pts[0], pts[1], t)!, Offset.lerp(pts[3], pts[2], t)!, grid);
      canvas.drawLine(Offset.lerp(pts[0], pts[3], t)!, Offset.lerp(pts[1], pts[2], t)!, grid);
    }
    // Small white edge handles at the middle of each side (as in the design).
    final dot = Paint()..color = AppColors.onCamera;
    for (var i = 0; i < pts.length; i++) {
      canvas.drawCircle(Offset.lerp(pts[i], pts[(i + 1) % pts.length], 0.5)!, 6, dot);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) => old.corners != corners;
}
