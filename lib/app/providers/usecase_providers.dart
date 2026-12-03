import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases/documents/add_page.dart';
import '../../domain/usecases/documents/build_pages.dart';
import '../../domain/usecases/documents/delete_document.dart';
import '../../domain/usecases/documents/delete_page.dart';
import '../../domain/usecases/documents/get_documents.dart';
import '../../domain/usecases/documents/move_to_folder.dart';
import '../../domain/usecases/documents/rename_document.dart';
import '../../domain/usecases/documents/reorder_pages.dart';
import '../../domain/usecases/documents/save_document.dart';
import '../../domain/usecases/documents/search_documents.dart';
import '../../domain/usecases/editing/apply_filter.dart';
import '../../domain/usecases/editing/crop_page.dart';
import '../../domain/usecases/editing/reprocess_page.dart';
import '../../domain/usecases/editing/rotate_page.dart';
import '../../domain/usecases/export/export_document.dart';
import '../../domain/usecases/export/save_export.dart';
import '../../domain/usecases/export/share_document.dart';
import '../../domain/usecases/folders/create_folder.dart';
import '../../domain/usecases/folders/delete_folder.dart';
import '../../domain/usecases/folders/get_folders.dart';
import '../../domain/usecases/scan/import_images.dart';
import '../../domain/usecases/scan/import_pdf.dart';
import '../../domain/usecases/scan/scan_document.dart';
import 'data_providers.dart';

// ---- helpers shared by several use cases ----
final buildPagesProvider = Provider((ref) => BuildPages(ref.watch(storageServiceProvider), ref.watch(imageProcessorProvider)));
final reprocessPageProvider = Provider((ref) => ReprocessPage(ref.watch(documentRepositoryProvider), ref.watch(imageProcessorProvider)));

// ---- scan ----
final scanDocumentProvider = Provider((ref) => ScanDocument(ref.watch(scannerServiceProvider)));
final importImagesProvider = Provider((ref) => ImportImages(ref.watch(importServiceProvider)));
final importPdfProvider = Provider((ref) => ImportPdf(ref.watch(importServiceProvider), ref.watch(pdfPagesServiceProvider), ref.watch(storageServiceProvider)));

// ---- documents ----
final saveDocumentProvider = Provider(
  (ref) => SaveDocument(ref.watch(documentRepositoryProvider), ref.watch(storageServiceProvider), ref.watch(buildPagesProvider)),
);
final getDocumentsProvider = Provider((ref) => GetDocuments(ref.watch(documentRepositoryProvider)));
final searchDocumentsProvider = Provider((ref) => SearchDocuments(ref.watch(documentRepositoryProvider)));
final renameDocumentProvider = Provider((ref) => RenameDocument(ref.watch(documentRepositoryProvider)));
final deleteDocumentProvider = Provider((ref) => DeleteDocument(ref.watch(documentRepositoryProvider)));
final moveToFolderProvider = Provider((ref) => MoveToFolder(ref.watch(documentRepositoryProvider)));
final reorderPagesProvider = Provider((ref) => ReorderPages(ref.watch(documentRepositoryProvider)));
final addPageProvider = Provider((ref) => AddPage(ref.watch(documentRepositoryProvider), ref.watch(buildPagesProvider)));
final deletePageProvider = Provider((ref) => DeletePage(ref.watch(documentRepositoryProvider)));

// ---- folders ----
final getFoldersProvider = Provider((ref) => GetFolders(ref.watch(folderRepositoryProvider)));
final createFolderProvider = Provider((ref) => CreateFolder(ref.watch(folderRepositoryProvider)));
final deleteFolderProvider = Provider((ref) => DeleteFolder(ref.watch(folderRepositoryProvider)));

// ---- editing ----
final applyFilterProvider = Provider((ref) => ApplyFilter(ref.watch(documentRepositoryProvider), ref.watch(reprocessPageProvider)));
final cropPageProvider = Provider((ref) => CropPage(ref.watch(documentRepositoryProvider), ref.watch(reprocessPageProvider)));
final rotatePageProvider = Provider((ref) => RotatePage(ref.watch(documentRepositoryProvider), ref.watch(reprocessPageProvider)));

// ---- export ----
final exportDocumentProvider = Provider(
  (ref) => ExportDocument(
    ref.watch(documentRepositoryProvider),
    ref.watch(storageServiceProvider),
    ref.watch(imageProcessorProvider),
    ref.watch(pdfServiceProvider),
  ),
);
final saveExportProvider = Provider((ref) => SaveExport(ref.watch(exportDocumentProvider), ref.watch(fileSaveServiceProvider)));
final shareDocumentProvider =Provider((ref) => ShareDocument(ref.watch(exportDocumentProvider), ref.watch(shareServiceProvider)));
