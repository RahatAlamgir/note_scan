import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/document_repository_impl.dart';
import '../../data/repositories/folder_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/services/image_processor_impl.dart';
import '../../data/services/file_save_service_impl.dart';
import '../../data/services/import_service_impl.dart';
import '../../domain/services/file_save_service.dart';
import '../../data/services/docx_pages_service_impl.dart';
import '../../data/services/pptx_pages_service_impl.dart';
import '../../data/services/incoming_file_service_impl.dart';
import '../../data/services/pdf_pages_service_impl.dart';
import '../../domain/services/docx_pages_service.dart';
import '../../domain/services/pptx_pages_service.dart';
import '../../domain/services/incoming_file_service.dart';
import '../../domain/services/pdf_pages_service.dart';
import '../../data/services/pdf_service_impl.dart';
import '../../data/services/camera_service_impl.dart';
import '../../data/services/share_service_impl.dart';
import '../../data/storage/file_storage.dart';
import '../../domain/repositories/document_repository.dart';
import '../../domain/repositories/folder_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/services/image_processor.dart';
import '../../domain/services/import_service.dart';
import '../../domain/services/pdf_service.dart';
import '../../domain/services/camera_service.dart';
import '../../domain/services/share_service.dart';
import '../../domain/services/storage_service.dart';

/// The SQLite database. Closed when the app's provider scope is disposed.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});

/// File storage under the app documents folder.
final storageServiceProvider = Provider<StorageService>((ref) => FileStorage(getApplicationDocumentsDirectory));

/// Creates a fresh camera for each scan screen.
final cameraServiceFactoryProvider = Provider<CameraService Function()>((ref) => CameraServiceImpl.new);
final importServiceProvider = Provider<ImportService>((ref) => ImportServiceImpl());
final imageProcessorProvider = Provider<ImageProcessor>((ref) => const ImageProcessorImpl());
final pdfServiceProvider = Provider<PdfService>((ref) => const PdfServiceImpl());
final fileSaveServiceProvider = Provider<FileSaveService>((ref) => const FileSaveServiceImpl());
final pdfPagesServiceProvider = Provider<PdfPagesService>((ref) => const PdfPagesServiceImpl());
final docxPagesServiceProvider = Provider<DocxPagesService>((ref) => const DocxPagesServiceImpl());
final pptxPagesServiceProvider = Provider<PptxPagesService>((ref) => const PptxPagesServiceImpl());
final incomingFileServiceProvider = Provider<IncomingFileService>((ref) => IncomingFileServiceImpl());
final shareServiceProvider = Provider<ShareService>((ref) => const ShareServiceImpl());

final documentRepositoryProvider = Provider<DocumentRepository>(
  (ref) => DocumentRepositoryImpl(ref.watch(databaseProvider), ref.watch(storageServiceProvider)),
);
final folderRepositoryProvider = Provider<FolderRepository>((ref) => FolderRepositoryImpl(ref.watch(databaseProvider)));
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => SettingsRepositoryImpl(ref.watch(databaseProvider)));
