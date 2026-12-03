import '../../core/utils/result.dart';
import '../enums/page_size.dart';

/// Creates PDF files.
abstract interface class PdfService {
  /// Builds one PDF with one page per image, in the given order.
  Future<Result<void>> buildPdf({
    required List<String> imagePaths,
    required String outputPath,
    PageSize pageSize = PageSize.a4,
    int quality = 85,
  });
}
