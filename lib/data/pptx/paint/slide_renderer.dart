import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../core/utils/cancel_token.dart';
import '../../docx/layout/laid_table.dart';
import '../../docx/layout/layout_env.dart';
import '../../docx/layout/stack_layout.dart';
import '../../docx/model/blocks.dart';
import '../../docx/paint/image_store.dart';
import '../model/slide_model.dart';
import 'geometry_path.dart';

/// Draws the slides of a [Presentation] as PNG pictures.
class SlideRenderer {
  const SlideRenderer();

  /// Writes one PNG per slide into [outputDir] and returns the paths.
  Future<List<String>> renderToFiles(
    Presentation p,
    String outputDir, {
    int maxSide = 2000,
    String prefix = 'pptx',
    CancelToken? cancel,
  }) async {
    await Directory(outputDir).create(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final paths = <String>[];
    await render(
      p,
      maxSide: maxSide,
      cancel: cancel,
      onSlide: (i, bytes) async {
        final path =
            '$outputDir${Platform.pathSeparator}${prefix}_${stamp}_${i + 1}.png';
        await File(path).writeAsBytes(bytes, flush: true);
        paths.add(path);
      },
    );
    if (cancel?.isCancelled ?? false) {
      for (final f in paths) {
        File(f).deleteSync();
      }
      return const [];
    }
    return paths;
  }

  /// Draws every slide and hands the PNG bytes to [onSlide].
  Future<int> render(
    Presentation p, {
    int maxSide = 2000,
    CancelToken? cancel,
    required Future<void> Function(int index, Uint8List png) onSlide,
  }) async {
    final images = ImageStore();
    try {
      await images.loadBytes(_pictures(p));
      for (var i = 0; i < p.slides.length; i++) {
        if (cancel?.isCancelled ?? false) break;
        await onSlide(i, await _drawSlide(p, p.slides[i], images, maxSide));
        await Future<void>.delayed(Duration.zero);
      }
      return p.slides.length;
    } finally {
      images.dispose();
    }
  }

  Set<Uint8List> _pictures(Presentation p) {
    final out = <Uint8List>{};
    for (final s in p.slides) {
      final bg = s.background;
      if (bg is PictureFill) out.add(bg.bytes);
      for (final n in s.nodes) {
        if (n is PictureNode) out.add(n.bytes);
        if (n is ShapeNode && n.fill is PictureFill)
          out.add((n.fill! as PictureFill).bytes);
      }
    }
    return out;
  }

  Future<Uint8List> _drawSlide(
    Presentation p,
    SlideModel slide,
    ImageStore images,
    int maxSide,
  ) async {
    final scale = maxSide / math.max(p.width, p.height);
    final w = math.max(1, (p.width * scale).round()),
        h = math.max(1, (p.height * scale).round());
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.scale(w / p.width, h / p.height);
    final page = ui.Rect.fromLTWH(0, 0, p.width, p.height);
    canvas.drawRect(page, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
    if (slide.background != null)
      _fillRect(canvas, slide.background!, page, images);

    final env = LayoutEnv(
      images: images.lookup,
      fields: (_) => '${slide.number}',
      defaultTab: 72,
    );
    for (final n in slide.nodes) {
      canvas.save();
      _place(canvas, n);
      switch (n) {
        case ShapeNode():
          _shape(canvas, n, images, env);
        case PictureNode():
          _picture(canvas, n, images);
        case LineNode():
          _line(canvas, n);
        case TableNode():
          final t = layoutTable(
            n.table,
            n.table.columns.fold(0.0, (a, b) => a + b),
            env,
          );
          t.paint(canvas, 0, 0);
          t.dispose();
      }
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  }

  /// Moves the canvas so the node's own box has its corner at (0, 0), rotated
  /// around its centre. Flips are applied by each drawing function.
  void _place(ui.Canvas canvas, SlideNode n) {
    canvas.translate(n.x, n.y);
    if (n.rotation != 0) {
      canvas.translate(n.w / 2, n.h / 2);
      canvas.rotate(n.rotation * math.pi / 180);
      canvas.translate(-n.w / 2, -n.h / 2);
    }
  }

  void _flip(ui.Canvas canvas, SlideNode n) {
    if (!n.flipH && !n.flipV) return;
    canvas.translate(n.w / 2, n.h / 2);
    canvas.scale(n.flipH ? -1 : 1, n.flipV ? -1 : 1);
    canvas.translate(-n.w / 2, -n.h / 2);
  }

  // ---------------------------------------------------------------- shapes

  void _shape(ui.Canvas canvas, ShapeNode n, ImageStore images, LayoutEnv env) {
    final w = n.w, h = n.h;
    final isLine =
        n.geometry.preset == 'line' ||
        n.geometry.preset == 'straightConnector1';
    canvas.save();
    _flip(canvas, n);
    final path = geometryPath(n.geometry, w, h);
    final fill = n.fill;
    if (fill != null && !isLine) {
      canvas.save();
      canvas.clipPath(path, doAntiAlias: true);
      _fillRect(canvas, fill, ui.Rect.fromLTWH(0, 0, w, h), images, path: path);
      canvas.restore();
    }
    final stroke = n.stroke;
    if (stroke != null) _stroke(canvas, path, stroke);
    canvas.restore();

    if (n.text.isEmpty) return;
    var left = n.insets[0], top = n.insets[1];
    var inner = w - n.insets[0] - n.insets[2];
    if (inner < 4) inner = 4;
    // "Do not wrap": lay out wider, then shift by the alignment.
    var layoutW = inner;
    var shift = 0.0;
    if (!n.wrap) {
      layoutW = inner * 1.2 + 20;
      final first = n.text.whereType<ParagraphBlock>().firstOrNull;
      final align = first?.props.align ?? 'left';
      shift = align == 'center'
          ? -(layoutW - inner) / 2
          : (align == 'right' ? -(layoutW - inner) : 0);
    }
    final stack = layoutBlocks(n.text, layoutW, env);
    final avail = h - n.insets[1] - n.insets[3];
    var dy = 0.0;
    if (n.anchor == 'ctr') dy = (avail - stack.height) / 2;
    if (n.anchor == 'b') dy = avail - stack.height;
    stack.paint(canvas, left + shift, top + dy);
    stack.dispose();
  }

  void _line(ui.Canvas canvas, LineNode n) {
    canvas.save();
    _flip(canvas, n);
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(n.w, n.h);
    _stroke(canvas, path, n.stroke);
    canvas.restore();
  }

  void _stroke(ui.Canvas canvas, ui.Path path, SlideStroke s) {
    final paint = ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = s.width
      ..color = ui.Color(s.color)
      ..strokeJoin = ui.StrokeJoin.round;
    final u = math.max(s.width, 1.0);
    final shape = switch (s.dash) {
      'dash' || 'sysDash' || 'lgDash' => dashed(
        path,
        u * (s.dash == 'lgDash' ? 8 : 4),
        u * (s.dash == 'sysDash' ? 3 : 3),
      ),
      'dot' || 'sysDot' => dashed(path, u, u * 2),
      'dashDot' || 'lgDashDot' || 'sysDashDot' => dashed(path, u * 5, u * 3),
      _ => path,
    };
    canvas.drawPath(shape, paint);
  }

  // ---------------------------------------------------------------- fills

  /// Paints [fill] over [rect] (the caller has clipped to the shape).
  void _fillRect(
    ui.Canvas canvas,
    SlideFill fill,
    ui.Rect rect,
    ImageStore images, {
    ui.Path? path,
  }) {
    switch (fill) {
      case SolidFill():
        canvas.drawRect(rect, ui.Paint()..color = ui.Color(fill.color));
      case GradientFill():
        final paint = ui.Paint();
        final colors = [for (final c in fill.stops) ui.Color(c)];
        if (fill.radial) {
          paint.shader = ui.Gradient.radial(
            rect.center,
            math.max(rect.width, rect.height) / 2,
            colors,
            fill.positions,
          );
        } else {
          final a = fill.angle * math.pi / 180;
          final dx = math.cos(a), dy = math.sin(a);
          final half = (rect.width * dx.abs() + rect.height * dy.abs()) / 2;
          final c = rect.center;
          paint.shader = ui.Gradient.linear(
            ui.Offset(c.dx - dx * half, c.dy - dy * half),
            ui.Offset(c.dx + dx * half, c.dy + dy * half),
            colors,
            fill.positions,
          );
        }
        canvas.drawRect(rect, paint);
      case PictureFill():
        final img = images.lookup(fill.bytes);
        if (img != null) _drawImage(canvas, img, rect, fill.crop, fit: true);
    }
  }

  void _picture(ui.Canvas canvas, PictureNode n, ImageStore images) {
    final img = images.lookup(n.bytes);
    if (img == null) return;
    canvas.save();
    _flip(canvas, n);
    final rect = ui.Rect.fromLTWH(0, 0, n.w, n.h);
    final path = n.geometry == 'rect'
        ? null
        : geometryPath(Geometry(n.geometry), n.w, n.h);
    if (path != null) canvas.clipPath(path, doAntiAlias: true);
    _drawImage(canvas, img, rect, n.crop);
    canvas.restore();
    final stroke = n.stroke;
    if (stroke != null) {
      canvas.save();
      _flip(canvas, n);
      _stroke(canvas, path ?? (ui.Path()..addRect(rect)), stroke);
      canvas.restore();
    }
  }

  /// Draws [img] into [dest]; [crop] fractions (l, t, r, b) are cut off first.
  /// With [fit] the picture covers the box (cropping the overflow).
  void _drawImage(
    ui.Canvas canvas,
    ui.Image img,
    ui.Rect dest,
    List<double>? crop, {
    bool fit = false,
  }) {
    final iw = img.width.toDouble(), ih = img.height.toDouble();
    var src = ui.Rect.fromLTRB(
      iw * (crop?[0] ?? 0),
      ih * (crop?[1] ?? 0),
      iw * (1 - (crop?[2] ?? 0)),
      ih * (1 - (crop?[3] ?? 0)),
    );
    if (src.width <= 0 || src.height <= 0) src = ui.Rect.fromLTWH(0, 0, iw, ih);
    if (fit) {
      final ratio = dest.width / dest.height, sr = src.width / src.height;
      if (sr > ratio) {
        final nw = src.height * ratio;
        src = ui.Rect.fromLTWH(
          src.left + (src.width - nw) / 2,
          src.top,
          nw,
          src.height,
        );
      } else {
        final nh = src.width / ratio;
        src = ui.Rect.fromLTWH(
          src.left,
          src.top + (src.height - nh) / 2,
          src.width,
          nh,
        );
      }
    }
    canvas.drawImageRect(
      img,
      src,
      dest,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
  }
}
