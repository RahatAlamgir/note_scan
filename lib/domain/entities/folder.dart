/// A folder that groups documents.
class Folder {
  const Folder({
    required this.id,
    required this.name,
    required this.createdAt,
    this.parentId,
    this.documentCount = 0,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final String? parentId;

  /// Number of documents inside (filled by queries that count them).
  final int documentCount;

  Folder copyWith({String? name, int? documentCount}) {
    return Folder(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      parentId: parentId,
      documentCount: documentCount ?? this.documentCount,
    );
  }
}
