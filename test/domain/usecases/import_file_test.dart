import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/core/utils/result.dart';
import 'package:note_scan/domain/services/docx_pages_service.dart';
import 'package:note_scan/domain/services/import_service.dart';
import 'package:note_scan/domain/services/pdf_pages_service.dart';
import 'package:note_scan/domain/services/pptx_pages_service.dart';
import 'package:note_scan/domain/services/storage_service.dart';
import 'package:note_scan/domain/usecases/scan/import_file.dart';

class _Import extends Mock implements ImportService {}

class _Pdf extends Mock implements PdfPagesService {}

class _Docx extends Mock implements DocxPagesService {}

class _Pptx extends Mock implements PptxPagesService {}

class _Storage extends Mock implements StorageService {}

void main() {
  late _Import import;
  late _Pdf pdf;
  late _Docx docx;
  late _Pptx pptx;
  late _Storage storage;
  late ImportFile useCase;

  setUp(() {
    import = _Import();
    pdf = _Pdf();
    docx = _Docx();
    pptx = _Pptx();
    storage = _Storage();
    useCase = ImportFile(import, pdf, docx, pptx, storage);
    when(() => storage.exportsDir())
        .thenAnswer((_) async => const Result.ok('/out'));
    when(
      () => pdf.renderPages(
        pdfPath: any(named: 'pdfPath'),
        outputDir: any(named: 'outputDir'),
        cancel: any(named: 'cancel'),
      ),
    ).thenAnswer((_) async => const Result.ok(['/out/p1.jpg']));
    when(
      () => docx.renderPages(
        docxPath: any(named: 'docxPath'),
        outputDir: any(named: 'outputDir'),
        cancel: any(named: 'cancel'),
      ),
    ).thenAnswer((_) async => const Result.ok(['/out/w1.png', '/out/w2.png']));
  });

  test('a .docx file is drawn by the Word service', () async {
    final result = await useCase.fromPath('/files/Report.DOCX');
    final file = result.valueOrNull!;
    expect(file.pages.map((d) => d.sourcePath), ['/out/w1.png', '/out/w2.png']);
    expect(file.name, 'Report');
    expect(file.openAsReader, isTrue);
    verifyNever(
      () => pdf.renderPages(
        pdfPath: any(named: 'pdfPath'),
        outputDir: any(named: 'outputDir'),
        cancel: any(named: 'cancel'),
      ),
    );
  });

  test('a .pptx file is drawn by the PowerPoint service and opened as a reader', () async {
    when(() => pptx.renderPages(pptxPath: any(named: 'pptxPath'), outputDir: any(named: 'outputDir'), cancel: any(named: 'cancel'))).thenAnswer((_) async => const Result.ok(['/out/s1.png']));
    final file = (await useCase.fromPath('/files/Deck.PPTX')).valueOrNull!;
    expect(file.pages.single.sourcePath, '/out/s1.png');
    expect(file.name, 'Deck');
    expect(file.openAsReader, isTrue);
    verifyNever(() => docx.renderPages(docxPath: any(named: 'docxPath'), outputDir: any(named: 'outputDir'), cancel: any(named: 'cancel')));
  });

  test('a .pdf file is drawn by the PDF service', () async {
    final result = await useCase.fromPath('/files/a.pdf');
    expect(result.valueOrNull!.pages.single.sourcePath, '/out/p1.jpg');
    expect(result.valueOrNull!.openAsReader, isFalse);
  });

  test('picking: cancelling gives null, a picker error is passed on', () async {
    when(() => import.pickDocument())
        .thenAnswer((_) async => const Result.ok(null));
    expect((await useCase.pick()).valueOrNull, isNull);
    when(() => import.pickDocument())
        .thenAnswer((_) async => const Result.err(ScanFailure('no picker')));
    expect((await useCase.pick()).failureOrNull, isA<ScanFailure>());
  });

  test('a file handed over by another app skips the picker', () async {
    final result = await useCase.fromPath('/cache/incoming/1/Letter.docx');
    expect(result.valueOrNull!.name, 'Letter');
    expect(result.valueOrNull!.openAsReader, isTrue);
    verifyNever(() => import.pickDocument());
  });
}
