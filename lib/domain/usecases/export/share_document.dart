import '../../../core/utils/result.dart';
import '../../entities/export_options.dart';
import '../../services/share_service.dart';
import 'export_document.dart';

/// Exports a document and opens the system share sheet with the files.
class ShareDocument {
  ShareDocument(this._export, this._share);

  final ExportDocument _export;
  final ShareService _share;

  Future<Result<void>> call(String documentId, ExportOptions options, {String? subject}) async {
    final exported = await _export(documentId, options);
    final files = exported.valueOrNull;
    if (files == null) return Result.err(exported.failureOrNull!);
    return _share.shareFiles(files, subject: subject);
  }
}
