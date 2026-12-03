import '../../../core/utils/result.dart';
import '../../entities/export_options.dart';
import '../../services/file_save_service.dart';
import 'export_document.dart';

/// Exports a document and lets the user save the files to their device.
class SaveExport {
  SaveExport(this._export, this._saver);

  final ExportDocument _export;
  final FileSaveService _saver;

  /// Returns how many files were saved (0 if the user cancelled).
  Future<Result<int>> call(String documentId, ExportOptions options) async {
    final exported = await _export(documentId, options);
    final files = exported.valueOrNull;
    if (files == null) return Result.err(exported.failureOrNull!);
    return _saver.saveFiles(files);
  }
}
