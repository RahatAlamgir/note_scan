import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/services/storage_service.dart';

/// Keeps files under one root folder (the app documents directory):
///
/// ```
/// scans/{documentId}/original_n.jpg, processed_n.jpg, thumb_n.jpg
/// exports/  (temporary)
/// ```
class FileStorage implements StorageService {
  FileStorage(this._root);

  /// Resolves the root folder (path_provider in the app, a temp dir in tests).
  final Future<Directory> Function() _root;

  Future<Directory> _dir(String relative) async {
    final dir = Directory(p.join((await _root()).path, relative));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action, String message) {
    return Result.guard(action, onError: (e) => StorageFailure(message, cause: e));
  }

  @override
  Future<Result<String>> documentDir(String documentId) {
    return _guard(() async => (await _dir(p.join('scans', documentId))).path, 'Could not open the document folder.');
  }

  @override
  Future<Result<String>> exportsDir() => _guard(() async => (await _dir('exports')).path, 'Could not open the export folder.');

  @override
  Future<Result<void>> copyFile(String sourcePath, String destPath) {
    return _guard(() async {
      await Directory(p.dirname(destPath)).create(recursive: true);
      await File(sourcePath).copy(destPath);
    }, 'Could not copy the file.');
  }

  @override
  Future<Result<void>> deleteFile(String path) {
    return _guard(() async {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }, 'Could not delete the file.');
  }

  @override
  Future<Result<void>> deleteDocumentDir(String documentId) {
    return _guard(() async {
      final dir = Directory(p.join((await _root()).path, 'scans', documentId));
      if (await dir.exists()) await dir.delete(recursive: true);
    }, 'Could not delete the document files.');
  }

  @override
  Future<Result<void>> clearExports() {
    return _guard(() async {
      final dir = Directory(p.join((await _root()).path, 'exports'));
      if (await dir.exists()) await dir.delete(recursive: true);
    }, 'Could not clean the export folder.');
  }

  @override
  Future<Result<int>> scansSize() {
    return _guard(() async {
      final dir = Directory(p.join((await _root()).path, 'scans'));
      if (!await dir.exists()) return 0;
      var total = 0;
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) total += await entity.length();
      }
      return total;
    }, 'Could not measure the storage used.');
  }
}
