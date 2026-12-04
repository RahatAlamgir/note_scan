import '../../core/utils/result.dart';

/// Lets the user pick images, a PDF or a Word file from the device.
abstract interface class ImportService {
  /// Picked image paths; empty if the user cancelled.
  Future<Result<List<String>>> pickImages();

  /// Picked PDF or Word (.docx) path; null if the user cancelled.
  Future<Result<String?>> pickDocument();
}
