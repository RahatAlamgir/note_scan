import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/cancel_token.dart';
import '../../core/utils/result.dart';
import '../../domain/services/pdf_pages_service.dart';

/// [PdfPagesService] using pdfrx (PDFium) to draw the pages.
class PdfPagesServiceImpl implements PdfPagesService {
  const PdfPagesServiceImpl();

  @override
  Future<Result<List<String>>> renderPages({
    required String pdfPath,
    required String outputDir,
    int maxSide = 2000,
    CancelToken? cancel,
  }) async {
    PdfDocument? document;
    try {
      await pdfrxFlutterInitialize();
      document = await PdfDocument.openFile(pdfPath);
      await Directory(outputDir).create(recursive: true);
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final paths = <String>[];
      for (var i = 0; i < document.pages.length; i++) {
        if (cancel?.isCancelled ?? false) {
          for (final f in paths) {
            File(f).deleteSync();
          }
          return const Result.err(CancelledFailure());
        }
        final page = document.pages[i];
        final scale = maxSide / math.max(page.width, page.height);
        final width = math.max(1, (page.width * scale).round());
        final height = math.max(1, (page.height * scale).round());
        final image = await page.render(
          width: width,
          height: height,
          fullWidth: width.toDouble(),
          fullHeight: height.toDouble(),
          backgroundColor: 0xFFFFFFFF,
        );
        if (image == null)
          return const Result.err(
            PdfFailure('A page of this PDF could not be drawn.'),
          );
        final bytes = Uint8List.fromList(image.pixels);
        final w = image.width, h = image.height;
        image.dispose();
        final output = p.join(outputDir, 'pdf_${stamp}_${i + 1}.jpg');
        await Isolate.run(() {
          final decoded = img.Image.fromBytes(
            width: w,
            height: h,
            bytes: bytes.buffer,
            order: img.ChannelOrder.bgra,
            numChannels: 4,
          );
          File(
            output,
          ).writeAsBytesSync(img.encodeJpg(decoded, quality: 90), flush: true);
        });
        paths.add(output);
      }
      return Result.ok(paths);
    } on Object catch (e) {
      return Result.err(PdfFailure('This PDF could not be opened.', cause: e));
    } finally {
      await document?.dispose();
    }
  }
}
