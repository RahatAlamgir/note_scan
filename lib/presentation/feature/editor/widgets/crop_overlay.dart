import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_colors.dart';
import '../controller/editor_controller.dart';

/// Pixel size of an image file (null while loading).
final imageSizeProvider = FutureProvider.family<Size?, String>((ref, path) async {
  final buffer = await ui.ImmutableBuffer.fromFilePath(path);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = Size(descriptor.width.toDouble(), descriptor.height.toDouble());
    descriptor.dispose();
    return size;
  } finally {
    buffer.dispose();
  }
});

/// The page picture with a darkened outside area, the crop quad and four
/// draggable corner handles. Fills its parent and keeps the picture's shape.
/// The handles stick out of the picture by half their size, so the widget
/// keeps a margin around it (touches outside a widget's box are ignored).
class CropOverlay extends ConsumerWidget {
  const CropOverlay({super.key});

  static const double _handle = 44;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(editorControllerProvider.select((s) => s.current?.rotatedPath));
    if (path == null) return const Center(child: CircularProgressIndicator());
    final size = ref.watch(imageSizeProvider(path)).value;
    if (size == null) return const Center(child: CircularProgressIndicator());
    return LayoutBuilder(
      builder: (context, box) {
        const margin = _handle / 2;
        final availW = box.maxWidth - 2 * margin;
        final availH = box.maxHeight - 2 * margin;
        final aspect = size.width / size.height;
        var w = availW;
        var h = w / aspect;
        if (h > availH) {
          h = availH;
          w = h * aspect;
        }
        return Center(
          child: SizedBox(
            width: w + 2 * margin,
            height: h + 2 * margin,
            child: _Quad(path: path, image: Size(w, h)),
          ),
        );
      },
    );
  }
}

class _Quad extends ConsumerWidget {
  const _Quad({required this.path, required this.image});

  final String path;

  /// Size of the picture itself (without the margin).
  final Size image;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final corners = ref.watch(editorControllerProvider.select((s) => s.cropCorners));
    final c = ref.read(editorControllerProvider.notifier);
    const margin = CropOverlay._handle / 2;
    Offset px(Offset n) => Offset(margin + n.dx * image.width, margin + n.dy * image.height);
    return Stack(
      children: [
        Positioned(
          left: margin,
          top: margin,
          width: image.width,
          height: image.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.file(File(path), key: ValueKey(path), fit: BoxFit.fill, gaplessPlayback: true, cacheWidth: 1440),
          ),
        ),
        Positioned(
          left: margin,
          top: margin,
          width: image.width,
          height: image.height,
          child: CustomPaint(painter: _CropPainter(corners: corners)),
        ),
        for (var i = 0; i < corners.length; i++)
          Positioned(
            left: px(corners[i]).dx - margin,
            top: px(corners[i]).dy - margin,
            width: CropOverlay._handle,
            height: CropOverlay._handle,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (d) {
                final p = px(corners[i]) + d.delta;
                c.moveCorner(i, Offset((p.dx - margin) / image.width, (p.dy - margin) / image.height));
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
