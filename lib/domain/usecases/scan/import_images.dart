import '../../../core/utils/result.dart';
import '../../entities/page_draft.dart';
import '../../services/import_service.dart';

/// Lets the user pick photos from the gallery and returns them as drafts.
class ImportImages {
  ImportImages(this._import);

  final ImportService _import;

  /// Empty list when the user cancelled.
  Future<Result<List<PageDraft>>> call() async {
    final result = await _import.pickImages();
    return result.map((paths) => [for (final p in paths) PageDraft(sourcePath: p)]);
  }
}
