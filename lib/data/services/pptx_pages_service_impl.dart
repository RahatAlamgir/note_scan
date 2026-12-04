import 'dart:io';
import 'dart:isolate';

import '../../core/errors/failures.dart';
import '../../core/utils/cancel_token.dart';
import '../../core/utils/result.dart';
import '../../domain/services/pptx_pages_service.dart';
import '../pptx/paint/slide_renderer.dart';
import '../pptx/pptx_reader.dart';

/// [PptxPagesService] that reads the file itself ([PptxReader]) and draws the
/// slides with Flutter's canvas ([SlideRenderer]).
class PptxPagesServiceImpl implements PptxPagesService {
  const PptxPagesServiceImpl();

  @override
  Future<Result<List<String>>> renderPages({
    required String pptxPath,
    required String outputDir,
    int maxSide = 2000,
    CancelToken? cancel,
  }) async {
    try {
      final bytes = await File(pptxPath).readAsBytes();
      final presentation = await Isolate.run(
        () => const PptxReader().read(bytes),
      );
      final paths = await const SlideRenderer().renderToFiles(
        presentation,
        outputDir,
        maxSide: maxSide,
        cancel: cancel,
      );
      if (cancel?.isCancelled ?? false)
        return const Result.err(CancelledFailure());
      if (paths.isEmpty)
        return const Result.err(
          PptxFailure('This PowerPoint file has no slides to show.'),
        );
      return Result.ok(paths);
    } on FormatException catch (e) {
      return Result.err(
        PptxFailure(
          'This is not a PowerPoint (.pptx) file, or it is damaged. Older .ppt files are not supported.',
          cause: e,
        ),
      );
    } on Object catch (e) {
      return Result.err(
        PptxFailure('This PowerPoint file could not be opened.', cause: e),
      );
    }
  }
}
