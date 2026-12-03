import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/enums/page_size.dart';
import '../../domain/services/pdf_service.dart';

/// [PdfService] built on the `pdf` package. Runs in an isolate.
class PdfServiceImpl implements PdfService {
  const PdfServiceImpl();

  @override
  Future<Result<void>> buildPdf({
    required List<String> imagePaths,
    required String outputPath,
    PageSize pageSize = PageSize.a4,
    int quality = 85,
  }) {
    if (imagePaths.isEmpty) {
      return Future.value(
        const Result.err(PdfFailure('There are no pages to put in the PDF.')),
      );
    }
    return Result.guard(
      () =>
          Isolate.run(() => _build(imagePaths, outputPath, pageSize, quality)),
      onError: (e) => PdfFailure('Could not create the PDF.', cause: e),
    );
  }

  static Future<void> _build(
    List<String> paths,
    String outputPath,
    PageSize size,
    int quality,
  ) async {
    final doc = pw.Document();
    for (final path in paths) {
      final image = pw.MemoryImage(_jpegBytes(path, quality));
      final format = _format(size, image.width ?? 1, image.height ?? 1);
      doc.addPage(
        pw.Page(
          pageFormat: format,
          margin: pw.EdgeInsets.zero,
          build: (_) =>
              pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
        ),
      );
    }
    final file = File(outputPath);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(await doc.save(), flush: true);
  }

  /// Image bytes as JPEG at [quality] (PNG/other inputs are converted).
  static Uint8List _jpegBytes(String path, int quality) {
    final bytes = File(path).readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw FormatException('Not a readable image: $path');
    return img.encodeJpg(decoded, quality: quality.clamp(1, 100));
  }

  static PdfPageFormat _format(PageSize size, int imageWidth, int imageHeight) {
    switch (size) {
      case PageSize.a4:
        return _oriented(PdfPageFormat.a4, imageWidth, imageHeight);
      case PageSize.letter:
        return _oriented(PdfPageFormat.letter, imageWidth, imageHeight);
      case PageSize.original:
        // Same shape as the image; longest side 842 points (like A4).
        final scale = 842 / math.max(imageWidth, imageHeight);
        return PdfPageFormat(imageWidth * scale, imageHeight * scale);
    }
  }

  /// Landscape pictures get a landscape page.
  static PdfPageFormat _oriented(PdfPageFormat base, int w, int h) =>
      w > h ? base.landscape : base.portrait;
}
