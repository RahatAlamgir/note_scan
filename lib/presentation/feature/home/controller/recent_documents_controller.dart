import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/placeholder/placeholder_document.dart';
import '../../../core/placeholder/placeholder_providers.dart';

/// Most recent documents for Home (placeholder data until Phase 5).
final recentDocumentsProvider = Provider<List<PlaceholderDocument>>((ref) {
  return ref.watch(placeholderDocumentsProvider).take(6).toList();
});
