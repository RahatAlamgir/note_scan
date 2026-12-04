import 'dart:typed_data';
import 'dart:ui' as ui;

import '../model/blocks.dart';
import 'laid_paragraph.dart';
import 'segments.dart';

/// Things layout needs from outside: decoded pictures and page-number values.
class LayoutEnv {
  const LayoutEnv({required this.images, required this.fields, this.defaultTab = 36});

  final ui.Image? Function(Uint8List bytes) images;
  final String Function(String kind) fields;
  final double defaultTab;

  /// Lays out one paragraph in [width] points.
  LaidParagraph paragraph(ParagraphBlock p, double width) {
    final rule = p.props.lineRule ?? 'auto';
    final multiple = rule == 'auto' ? (p.props.line ?? 1.0) : 1.0;
    final left = p.props.left ?? 0, right = p.props.right ?? 0;
    final builder = SegBuilder(lineMultiple: multiple, images: images, fields: fields, maxImageWidth: (width - left - right).clamp(20.0, 100000.0));
    return layoutParagraph(p, width: width, builder: builder, defaultTab: defaultTab);
  }
}
