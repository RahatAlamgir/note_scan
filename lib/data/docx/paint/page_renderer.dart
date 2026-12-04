import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../core/utils/cancel_token.dart';
import '../layout/layout_env.dart';
import '../layout/page_layout.dart';
import '../layout/paginator.dart';
import '../layout/stack_layout.dart';
import '../model/docx_document.dart';
import 'image_store.dart';

/// Draws the pages of a [DocxDocument] as PNG pictures.
class PageRenderer {
  const PageRenderer();

  /// Writes one PNG per page into [outputDir] and returns the paths.
  /// [maxSide] is the length in pixels of the longer page side.
  Future<List<String>> renderToFiles(DocxDocument doc, String outputDir, {int maxSide = 2000, String prefix = 'docx', CancelToken? cancel}) async {
    await Directory(outputDir).create(recursive: true);
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final paths = <String>[];
    await render(doc, maxSide: maxSide, cancel: cancel, onPage: (i, bytes) async {
      final path = '$outputDir${Platform.pathSeparator}${prefix}_${stamp}_${i + 1}.png';
      await File(path).writeAsBytes(bytes, flush: true);
      paths.add(path);
    });
    if (cancel?.isCancelled ?? false) {
      for (final f in paths) {
        File(f).deleteSync();
      }
      return const [];
    }
    return paths;
  }

  /// Draws every page and hands the PNG bytes to [onPage].
  Future<int> render(DocxDocument doc, {int maxSide = 2000, CancelToken? cancel, required Future<void> Function(int index, Uint8List png) onPage}) async {
    final images = ImageStore();
    PagedDocument? paged;
    try {
      await images.load(doc);
      final bodyEnv = LayoutEnv(images: images.lookup, fields: (_) => '1');
      paged = Paginator(doc, bodyEnv).run();
      final total = paged.pages.length;
      for (var i = 0; i < total; i++) {
        if (cancel?.isCancelled ?? false) break;
        final bytes = await _drawPage(paged.pages[i], i + 1, total, images, maxSide);
        await onPage(i, bytes);
        await Future<void>.delayed(Duration.zero);
      }
      return total;
    } finally {
      paged?.dispose();
      images.dispose();
    }
  }

  Future<Uint8List> _drawPage(PageLayout page, int number, int total, ImageStore images, int maxSide) async {
    final s = page.setup;
    final scale = maxSide / math.max(s.width, s.height);
    final w = math.max(1, (s.width * scale).round()), h = math.max(1, (s.height * scale).round());
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.scale(w / s.width, h / s.height);
    canvas.drawRect(ui.Rect.fromLTWH(0, 0, s.width, s.height), ui.Paint()..color = const ui.Color(0xFFFFFFFF));
    _floats(canvas, page.floats.where((f) => f.behind), images);
    for (final draw in page.items) {
      draw(canvas);
    }
    _floats(canvas, page.floats.where((f) => !f.behind), images);

    final env = LayoutEnv(images: images.lookup, fields: (k) => k == 'NUMPAGES' ? '$total' : '$number');
    final header = page.header;
    if (header != null) {
      final stack = layoutBlocks(header.blocks, s.contentWidth, env);
      stack.paint(canvas, s.left, s.header);
      stack.dispose();
    }
    final footer = page.footer;
    if (footer != null) {
      final stack = layoutBlocks(footer.blocks, s.contentWidth, env);
      stack.paint(canvas, s.left, s.height - s.footer - stack.height);
      stack.dispose();
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  }

  void _floats(ui.Canvas canvas, Iterable<FloatDraw> floats, ImageStore images) {
    for (final f in floats) {
      f.paint(canvas, images.lookup);
    }
  }
}
