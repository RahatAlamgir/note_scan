import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'placeholder_document.dart';

/// TEMPORARY: lets Me > "Preview empty state" hide all sample documents so the
/// empty screens can be reviewed. Removed in Phase 5.
class EmptyPreviewController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final emptyPreviewProvider = NotifierProvider<EmptyPreviewController, bool>(EmptyPreviewController.new);

/// TEMPORARY: sample documents (empty while the empty preview is on).
final placeholderDocumentsProvider = Provider<List<PlaceholderDocument>>((ref) {
  return ref.watch(emptyPreviewProvider) ? const [] : PlaceholderDocument.samples;
});
