import 'package:uuid/uuid.dart';

import '../../../core/errors/failures.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/result.dart';
import '../../entities/document.dart';
import '../../entities/page_draft.dart';
import '../../repositories/document_repository.dart';
import '../../services/storage_service.dart';
import 'build_pages.dart';

/// Saves a new document from scanned or imported pages.
class SaveDocument {
  SaveDocument(this._repository, this._storage, this._buildPages, {DateTime Function()? clock, String Function()? newId})
      : _now = clock ?? DateTime.now,
        _newId = newId ?? (() => const Uuid().v4());

  final DocumentRepository _repository;
  final StorageService _storage;
  final BuildPages _buildPages;
  final DateTime Function() _now;
  final String Function() _newId;

  /// Name used when the user did not type one, e.g. "Scan 03-12-2026".
  static String defaultName(DateTime date) => 'Scan ${DateFormatter.forName(date)}';

  Future<Result<Document>> call({required List<PageDraft> pages, String? name, String? folderId}) async {
    if (pages.isEmpty) return const Result.err(ValidationFailure('There are no pages to save.'));
    final now = _now();
    final id = _newId();
    final trimmed = name?.trim() ?? '';

    final built = await _buildPages(documentId: id, drafts: pages);
    final scanPages = built.valueOrNull;
    if (scanPages == null) {
      await _storage.deleteDocumentDir(id);
      return Result.err(built.failureOrNull!);
    }

    final document = Document(
      id: id,
      name: trimmed.isEmpty ? defaultName(now) : trimmed,
      createdAt: now,
      updatedAt: now,
      folderId: folderId,
      pages: scanPages,
    );
    final saved = await _repository.createDocument(document);
    if (saved.isErr) {
      await _storage.deleteDocumentDir(id);
      return Result.err(saved.failureOrNull!);
    }
    return Result.ok(document);
  }
}
