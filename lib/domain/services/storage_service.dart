import '../../core/utils/result.dart';

/// Where files live on the device (see the storage layout in the system design).
abstract interface class StorageService {
  /// Folder of one document, created if missing: `scans/{documentId}/`.
  Future<Result<String>> documentDir(String documentId);

  /// Temporary folder for exported files, created if missing.
  Future<Result<String>> exportsDir();

  /// Copies [sourcePath] to [destPath] (parent folders are created).
  Future<Result<void>> copyFile(String sourcePath, String destPath);

  Future<Result<void>> deleteFile(String path);

  /// Deletes `scans/{documentId}/` with everything in it.
  Future<Result<void>> deleteDocumentDir(String documentId);

  /// Removes old files from the exports folder.
  Future<Result<void>> clearExports();

  /// Total size in bytes of all stored scans.
  Future<Result<int>> scansSize();
}
