import '../../core/utils/cancel_token.dart';
import '../../core/utils/result.dart';

/// Turns the pages of a PDF file into image files.
abstract interface class PdfPagesService {
  /// Renders every page of [pdfPath] as a JPEG inside [outputDir] and returns
  /// the image paths in page order.
  Future<Result<List<String>>> renderPages({
    required String pdfPath,
    required String outputDir,
    int maxSide = 2000,
    CancelToken? cancel,
  });
}
