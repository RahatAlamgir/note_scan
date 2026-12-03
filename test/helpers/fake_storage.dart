import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/core/utils/result.dart';
import 'package:note_scan/domain/services/storage_service.dart';

/// In-memory [StorageService] that records what happened (no real files).
class FakeStorage implements StorageService {
  final Set<String> files = {};
  final List<String> deletedDirs = [];
  final List<String> deletedFiles = [];

  /// When set, `copyFile` fails after this many successful copies.
  int? failCopyAfter;
  int _copies = 0;

  @override
  Future<Result<String>> documentDir(String documentId) async => Result.ok('/scans/$documentId');

  @override
  Future<Result<String>> exportsDir() async => const Result.ok('/exports');

  @override
  Future<Result<void>> copyFile(String sourcePath, String destPath) async {
    if (failCopyAfter != null && _copies >= failCopyAfter!) {
      return const Result.err(StorageFailure('disk full'));
    }
    _copies++;
    files.add(destPath);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> deleteFile(String path) async {
    files.remove(path);
    deletedFiles.add(path);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> deleteDocumentDir(String documentId) async {
    deletedDirs.add(documentId);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearExports() async => const Result.ok(null);

  @override
  Future<Result<int>> scansSize() async => const Result.ok(0);
}
