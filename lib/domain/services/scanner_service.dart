import '../../core/utils/result.dart';

/// Opens the document scanner (edge detection and crop UI).
abstract interface class ScannerService {
  /// Returns the scanned image paths, or an empty list if the user cancelled.
  Future<Result<List<String>>> scan();
}
