import 'package:mocktail/mocktail.dart';
import 'package:note_scan/domain/entities/crop_quad.dart';
import 'package:note_scan/domain/enums/export_format.dart';
import 'package:note_scan/domain/enums/page_filter.dart';
import 'package:note_scan/domain/enums/page_size.dart';
import 'package:note_scan/domain/repositories/document_repository.dart';
import 'package:note_scan/domain/repositories/folder_repository.dart';
import 'package:note_scan/domain/services/image_processor.dart';
import 'package:note_scan/domain/services/pdf_service.dart';

class MockDocumentRepository extends Mock implements DocumentRepository {}

class MockFolderRepository extends Mock implements FolderRepository {}

class MockImageProcessor extends Mock implements ImageProcessor {}

class MockPdfService extends Mock implements PdfService {}

/// Call once in `setUpAll` of any test file that uses `any()` with these types.
void registerFallbacks() {
  registerFallbackValue(PageFilter.original);
  registerFallbackValue(CropQuad.full);
  registerFallbackValue(ExportFormat.pdf);
  registerFallbackValue(PageSize.a4);
}
