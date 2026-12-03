import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/app_spacing.dart';
import '../../core/app_theme_ext.dart';

/// Placeholder "scanned paper" drawn with a painter. Fills the space it is
/// given. Replaced by a real image in Phase 5.
class PageThumbnail extends StatelessWidget {
  const PageThumbnail({
    super.key,
    this.tint,
    this.filter,
    this.radius = AppRadius.thumb,
    this.bordered = true,
    this.shadow = false,
    this.selectedBorder = false,
    this.imagePath,
  });

  /// Image file to show. When null (or unreadable) a drawn paper is shown.
  final String? imagePath;

  /// Colour of the small header bar (document accent).
  final Color? tint;

  /// Preview filter (see `PageFilterStyle`).
  final ColorFilter? filter;
  final double radius;
  final bool bordered;
  final bool shadow;

  /// Thick amber border used for the selected filter / page.
  final bool selectedBorder;

  @override
  Widget build(BuildContext context) {
    final Widget drawn = CustomPaint(painter: _PaperPainter(tint: tint), child: const SizedBox.expand());
    final Widget paper = imagePath == null
        ? drawn
        : Image.file(
            File(imagePath!),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            cacheWidth: 480,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => drawn,
          );
    final Widget filtered = filter == null ? paper : ColorFiltered(colorFilter: filter!, child: paper);
    final border = selectedBorder
        ? Border.all(color: context.colors.primary, width: 3)
        : bordered
            ? Border.all(color: context.lineColor)
            : null;
    // The border is drawn in front of the paper (position: foreground),
    // otherwise the paper would cover it.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? const [BoxShadow(color: Color(0x24000000), blurRadius: 8, offset: Offset(0, 2))] : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), border: border),
          child: filtered,
        ),
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter({this.tint});

  final Color? tint;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = AppColors.paper);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment(0.2, 0.2),
          colors: [Color(0x29463214), Color(0x00463214)],
        ).createShader(rect),
    );

    final w = size.width;
    final h = size.height;
    final left = w * 0.12;
    final barH = (h * 0.014).clamp(2.0, 6.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(left, h * 0.08, w * 0.38, barH), const Radius.circular(2)),
      Paint()..color = tint ?? const Color(0xFF2B2B2B),
    );

    final lineH = (h * 0.006).clamp(1.0, 3.0);
    final gap = (h * 0.055).clamp(5.0, 22.0);
    final linePaint = Paint()..color = const Color(0x8C282828);
    var i = 0;
    for (double y = h * 0.2; y < h * 0.86; y += gap, i++) {
      final end = i % 5 == 4 ? w * 0.55 : w * 0.88;
      canvas.drawRect(Rect.fromLTRB(left, y, end, y + lineH), linePaint);
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.tint != tint;
}
