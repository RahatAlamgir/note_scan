import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/data_providers.dart';

/// How much space the saved documents use.
class StorageUsage {
  const StorageUsage({required this.bytes, required this.documents, required this.pages});

  final int bytes;
  final int documents;
  final int pages;
}

/// Storage used by scans (updates when documents change).
final storageUsageProvider = StreamProvider.autoDispose<StorageUsage>((ref) async* {
  final storage = ref.watch(storageServiceProvider);
  await for (final docs in ref.watch(documentRepositoryProvider).watchDocuments()) {
    final size = (await storage.scansSize()).valueOrNull ?? 0;
    yield StorageUsage(bytes: size, documents: docs.length, pages: docs.fold(0, (sum, d) => sum + d.pageCount));
  }
});
