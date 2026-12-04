import 'dart:io';
import 'dart:isolate';

import '../../core/errors/failures.dart';
import '../../core/utils/cancel_token.dart';
import '../../core/utils/result.dart';
import '../../domain/services/docx_pages_service.dart';
import '../docx/docx_reader.dart';
import '../docx/paint/page_renderer.dart';

/// [DocxPagesService] that reads the file itself ([DocxReader]) and draws the
/// pages with Flutter's text engine ([PageRenderer]).
class DocxPagesServiceImpl implements DocxPagesService {
  const DocxPagesServiceImpl();

  @override
  Future<Result<List<String>>> renderPages({
    required String docxPath,
    required String outputDir,
    int maxSide = 2000,
    CancelToken? cancel,
  }) async {
    try {
      final bytes = await File(docxPath).readAsBytes();
      final doc = await Isolate.run(() => const DocxReader().read(bytes));
      final paths = await const PageRenderer().renderToFiles(
        doc,
        outputDir,
        maxSide: maxSide,
        cancel: cancel,
      );
      if (cancel?.isCancelled ?? false)
        return const Result.err(CancelledFailure());
      if (paths.isEmpty)
        return const Result.err(DocxFailure('This Word file has no pages.'));
      return Result.ok(paths);
    } on FormatException catch (e) {
      return Result.err(
        DocxFailure(
          'This is not a Word (.docx) file, or it is damaged. Older .doc files are not supported.',
          cause: e,
        ),
      );
    } on Object catch (e) {
      return Result.err(
        DocxFailure('This Word file could not be opened.', cause: e),
      );
    }
  }
}
