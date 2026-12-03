import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../domain/entities/document.dart';

/// Most recent documents for Home (live, newest first).
final recentDocumentsProvider = StreamProvider<List<Document>>((ref) {
  return ref.watch(documentRepositoryProvider).watchDocuments().map((docs) => docs.take(6).toList());
});
