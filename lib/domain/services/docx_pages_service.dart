import '../../core/utils/cancel_token.dart';
import '../../core/utils/result.dart';

/// Turns the pages of a Word (.docx) file into image files.
abstract interface class DocxPagesService {
  /// Draws every page of [docxPath] as a PNG inside [outputDir] and returns
  /// the image paths in page order.
  Future<Result<List<String>>> renderPages({
    required String docxPath,
    required String outputDir,
    int maxSide = 2000,
    CancelToken? cancel,
  });
}
