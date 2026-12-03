import '../../../core/utils/result.dart';
import '../../services/import_service.dart';

/// Lets the user pick a PDF file. (Turning its pages into images comes with
/// the PDF viewer in Phase 5.)
class ImportPdf {
  ImportPdf(this._import);

  final ImportService _import;

  /// Path of the PDF, or null when the user cancelled.
  Future<Result<String?>> call() => _import.pickPdf();
}
