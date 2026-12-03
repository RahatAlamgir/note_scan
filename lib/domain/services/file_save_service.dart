import '../../core/utils/result.dart';

/// Lets the user keep a copy of exported files (system "save as" dialog).
abstract interface class FileSaveService {
  /// Asks where to save each file. Returns how many files were saved
  /// (0 when the user cancelled).
  Future<Result<int>> saveFiles(List<String> paths);
}
