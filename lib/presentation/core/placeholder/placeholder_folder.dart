/// TEMPORARY sample folder for Phase 3 screens.
class PlaceholderFolder {
  const PlaceholderFolder({required this.id, required this.name, required this.fileCount});

  final String id;
  final String name;
  final int fileCount;

  /// Sample folders.
  static const List<PlaceholderFolder> samples = [
    PlaceholderFolder(id: 'fol-1', name: 'Signed Documents', fileCount: 4),
    PlaceholderFolder(id: 'fol-2', name: 'Receipts', fileCount: 9),
    PlaceholderFolder(id: 'fol-3', name: 'Study', fileCount: 7),
    PlaceholderFolder(id: 'fol-4', name: 'ID & Travel', fileCount: 3),
  ];
}
