import '../../core/utils/cancel_token.dart';
import '../../core/utils/result.dart';

/// Turns the slides of a PowerPoint (.pptx) file into image files.
abstract interface class PptxPagesService {
  /// Draws every slide of [pptxPath] as a PNG inside [outputDir] and returns
  /// the image paths in slide order.
  Future<Result<List<String>>> renderPages({
    required String pptxPath,
    required String outputDir,
    int maxSide = 2000,
    CancelToken? cancel,
  });
}
