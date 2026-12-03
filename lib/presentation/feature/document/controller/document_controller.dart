import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../domain/entities/document.dart';

/// One document with its pages (live; null once it is deleted).
final documentProvider = StreamProvider.autoDispose.family<Document?, String>((ref, id) {
  return ref.watch(documentRepositoryProvider).watchDocument(id);
});

/// Size in bytes of the page images of a document (for the header line).
final documentSizeProvider = FutureProvider.autoDispose.family<int, String>((ref, id) async {
  final doc = await ref.watch(documentProvider(id).future);
  var total = 0;
  for (final page in doc?.pages ?? const []) {
    try {
      total += await File(page.processedPath).length();
    } on FileSystemException {
      // missing file: not counted
    }
  }
  return total;
});
