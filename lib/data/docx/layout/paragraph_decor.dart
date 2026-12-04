import 'dart:ui';

import '../model/border.dart';
import '../model/para_props.dart';

/// Draws one border line along [a] to [b].
void paintBorderLine(Canvas canvas, DocxBorder b, Offset a, Offset c) {
  if (!b.visible) return;
  final paint = Paint()
    ..color = Color(b.color ?? 0xFF000000)
    ..strokeWidth = b.width < 0.25 ? 0.25 : b.width
    ..style = PaintingStyle.stroke;
  switch (b.style) {
    case 'double':
      final horizontal = (a.dy - c.dy).abs() < 0.01;
      final off = paint.strokeWidth * 1.1;
      final t = Paint.from(paint)..strokeWidth = paint.strokeWidth * 0.6;
      if (horizontal) {
        canvas.drawLine(a.translate(0, -off), c.translate(0, -off), t);
        canvas.drawLine(a.translate(0, off), c.translate(0, off), t);
      } else {
        canvas.drawLine(a.translate(-off, 0), c.translate(-off, 0), t);
        canvas.drawLine(a.translate(off, 0), c.translate(off, 0), t);
      }
    case 'dashed' || 'dashSmallGap' || 'dotted' || 'dotDash':
      final dash = b.style == 'dotted' ? paint.strokeWidth * 1.2 : paint.strokeWidth * 4;
      final gap = b.style == 'dotted' ? paint.strokeWidth * 1.2 : paint.strokeWidth * 2.5;
      final total = (c - a).distance;
      if (total == 0) return;
      final dir = (c - a) / total;
      var d = 0.0;
      while (d < total) {
        final e = (d + dash).clamp(0.0, total);
        canvas.drawLine(a + dir * d, a + dir * e, paint);
        d += dash + gap;
      }
    default:
      canvas.drawLine(a, c, paint);
  }
}

/// Paragraph background and borders around [box] (the paragraph's text area
/// including indents). [top] / [bottom] say whether this slice is the start /
/// end of the paragraph.
void paintParagraphDecor(Canvas canvas, ParaProps p, Rect box, {required bool top, required bool bottom}) {
  if (p.shade != null) {
    canvas.drawRect(box, Paint()..color = Color(p.shade!));
  }
  final bt = p.borderTop, bb = p.borderBottom, bl = p.borderLeft, br = p.borderRight;
  if (top && bt != null) paintBorderLine(canvas, bt, box.topLeft.translate(-(bl?.space ?? 0), -bt.space), box.topRight.translate(br?.space ?? 0, -bt.space));
  if (bottom && bb != null) {
    paintBorderLine(canvas, bb, box.bottomLeft.translate(-(bl?.space ?? 0), bb.space), box.bottomRight.translate(br?.space ?? 0, bb.space));
  }
  if (bl != null) paintBorderLine(canvas, bl, box.topLeft.translate(-bl.space, 0), box.bottomLeft.translate(-bl.space, 0));
  if (br != null) paintBorderLine(canvas, br, box.topRight.translate(br.space, 0), box.bottomRight.translate(br.space, 0));
}
