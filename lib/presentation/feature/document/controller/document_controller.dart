import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/placeholder/placeholder_document.dart';

/// UI state of one document screen (placeholder until Phase 5).
class DocumentState {
  const DocumentState({required this.name, required this.pageCount, required this.dateLabel});

  final String name;
  final int pageCount;
  final String dateLabel;

  DocumentState copyWith({String? name, int? pageCount}) =>
      DocumentState(name: name ?? this.name, pageCount: pageCount ?? this.pageCount, dateLabel: dateLabel);
}

/// Holds the name and page count of the opened document.
class DocumentController extends Notifier<DocumentState> {
  DocumentController(this.documentId);

  final String documentId;

  @override
  DocumentState build() {
    final doc = PlaceholderDocument.samples.firstWhere((d) => d.id == documentId, orElse: () => PlaceholderDocument.samples.first);
    return DocumentState(name: doc.name, pageCount: doc.pageCount < 3 ? 3 : doc.pageCount, dateLabel: doc.dateLabel);
  }

  void rename(String name) => state = state.copyWith(name: name);

  void deletePage() => state = state.copyWith(pageCount: state.pageCount > 1 ? state.pageCount - 1 : 1);
}

final documentControllerProvider =
    NotifierProvider.autoDispose.family<DocumentController, DocumentState, String>(DocumentController.new);
