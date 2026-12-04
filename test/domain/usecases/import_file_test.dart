import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/core/utils/result.dart';
import 'package:note_scan/domain/services/docx_pages_service.dart';
import 'package:note_scan/domain/services/import_service.dart';
import 'package:note_scan/domain/services/pdf_pages_service.dart';
import 'package:note_scan/domain/services/storage_service.dart';
import 'package:note_scan/domain/usecases/scan/import_file.dart';

class _Import extends Mock implements ImportService {}

class _Pdf extends Mock implements PdfPagesService {}

class _Docx extends Mock implements DocxPagesService {}

class _Storage extends Mock implements StorageService {}

void main() {
  late _Import import;
  late _Pdf pdf;
  late _Docx docx;
  late _Storage storage;
  late ImportFile useCase;

  setUp(() {
    import = _Import();
    pdf = _Pdf();
    docx = _Docx();
    storage = _Storage();
    useCase = ImportFile(import, pdf, docx, storage);
    when(() => storage.exportsDir()).thenAnswer((_) async => const Result.ok('/out'));
    when(() => pdf.renderPages(pdfPath: any(named: 'pdfPath'), outputDir: any(named: 'outputDir'))).thenAnswer((_) async => const Result.ok(['/out/p1.jpg']));
    when(() => docx.renderPages(docxPath: any(named: 'docxPath'), outputDir: any(named: 'outputDir'))).thenAnswer((_) async => const Result.ok(['/out/w1.png', '/out/w2.png']));
  });

  test('a .docx file is drawn by the Word service', () async {
    when(() => import.pickDocument()).thenAnswer((_) async => const Result.ok('/files/Report.DOCX'));
    final result = await useCase();
    final file = result.valueOrNull!;
    expect(file.pages.map((d) => d.sourcePath), ['/out/w1.png', '/out/w2.png']);
    expect(file.name, 'Report');
    expect(file.openAsReader, isTrue);
    verifyNever(() => pdf.renderPages(pdfPath: any(named: 'pdfPath'), outputDir: any(named: 'outputDir')));
  });

  test('a .pdf file is drawn by the PDF service', () async {
    when(() => import.pickDocument()).thenAnswer((_) async => const Result.ok('/files/a.pdf'));
    final result = await useCase();
    expect(result.valueOrNull!.pages.single.sourcePath, '/out/p1.jpg');
    expect(result.valueOrNull!.openAsReader, isFalse);
  });

  test('cancelling gives an empty list, a picker error is passed on', () async {
    when(() => import.pickDocument()).thenAnswer((_) async => const Result.ok(null));
    expect((await useCase()).valueOrNull!.pages, isEmpty);
    when(() => import.pickDocument()).thenAnswer((_) async => const Result.err(ScanFailure('no picker')));
    expect((await useCase()).failureOrNull, isA<ScanFailure>());
  });
}
