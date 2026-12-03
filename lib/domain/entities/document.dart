import 'scan_page.dart';

/// A scanned document: a name and an ordered list of pages.
class Document {
  const Document({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.folderId,
    this.pages = const [],
    this.tags = const [],
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Folder the document is in; null means "not in a folder".
  final String? folderId;

  /// Pages sorted by [ScanPage.index].
  final List<ScanPage> pages;
  final List<String> tags;

  int get pageCount => pages.length;

  /// Thumbnail of the first page, or null for an empty document.
  String? get coverThumbnailPath => pages.isEmpty ? null : pages.first.thumbnailPath;

  Document copyWith({
    String? name,
    DateTime? updatedAt,
    String? folderId,
    bool clearFolder = false,
    List<ScanPage>? pages,
    List<String>? tags,
  }) {
    return Document(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      folderId: clearFolder ? null : (folderId ?? this.folderId),
      pages: pages ?? this.pages,
      tags: tags ?? this.tags,
    );
  }
}
