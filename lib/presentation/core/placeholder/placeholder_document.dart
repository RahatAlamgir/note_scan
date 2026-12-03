import 'package:material_ui/material_ui.dart';

/// TEMPORARY sample document for Phase 3 screens. Replaced by the domain
/// `Document` entity in Phase 4/5.
class PlaceholderDocument {
  const PlaceholderDocument({
    required this.id,
    required this.name,
    required this.dateLabel,
    required this.pageCount,
    required this.tint,
    this.folderId,
  });

  final String id;
  final String name;
  final String dateLabel;
  final int pageCount;

  /// Accent colour of the sample paper thumbnail.
  final Color tint;
  final String? folderId;

  /// Sample list shown on Home, Files and Dialogs.
  static const List<PlaceholderDocument> samples = [
    PlaceholderDocument(id: 'doc-1', name: 'Math Notes 03-12-2026', dateLabel: '03 Dec 2026', pageCount: 3, tint: Color(0xFFFFA000)),
    PlaceholderDocument(id: 'doc-2', name: 'Bank Receipt', dateLabel: '02 Dec 2026', pageCount: 1, tint: Color(0xFF2E7D32), folderId: 'fol-2'),
    PlaceholderDocument(id: 'doc-3', name: 'Lecture 5 – Physics', dateLabel: '30 Nov 2026', pageCount: 12, tint: Color(0xFFFB8C00), folderId: 'fol-3'),
    PlaceholderDocument(id: 'doc-4', name: 'Passport Copy', dateLabel: '21 Nov 2026', pageCount: 2, tint: Color(0xFF5B7FA6), folderId: 'fol-4'),
    PlaceholderDocument(id: 'doc-5', name: 'Grocery Bill', dateLabel: '18 Nov 2026', pageCount: 1, tint: Color(0xFFB3261E), folderId: 'fol-2'),
    PlaceholderDocument(id: 'doc-6', name: 'Rent Agreement', dateLabel: '04 Nov 2026', pageCount: 6, tint: Color(0xFF8A5600), folderId: 'fol-1'),
    PlaceholderDocument(id: 'doc-7', name: 'Tax Form', dateLabel: '01 Nov 2026', pageCount: 4, tint: Color(0xFF2E7D32), folderId: 'fol-1'),
  ];
}
