import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/services/file_save_service.dart';

/// [FileSaveService] using the system "save as" dialog (file_picker).
class FileSaveServiceImpl implements FileSaveService {
  const FileSaveServiceImpl();

  static const _mime = {
    'pdf': 'application/pdf',
    'png': 'image/png',
    'jpg': 'image/jpeg',
  };

  @override
  Future<Result<int>> saveFiles(List<String> paths) {
    return Result.guard(
      () async {
        var saved = 0;
        for (final path in paths) {
          final name = p.basename(path);
          final uri = await FilePicker.saveFile(
            fileName: name,
            bytes: await File(path).readAsBytes(),
            mimeType:
                _mime[p.extension(path).replaceFirst('.', '').toLowerCase()] ??
                'application/octet-stream',
          );
          if (uri == null) break; // cancelled
          saved++;
        }
        return saved;
      },
      onError: (e) => StorageFailure('The file could not be saved.', cause: e),
    );
  }
}
