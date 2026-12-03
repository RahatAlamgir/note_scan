import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/core/utils/result.dart';
import 'package:note_scan/domain/entities/export_options.dart';
import 'package:note_scan/domain/entities/folder.dart';
import 'package:note_scan/domain/enums/export_format.dart';
import 'package:note_scan/domain/usecases/documents/rename_document.dart';
import 'package:note_scan/domain/usecases/documents/reorder_pages.dart';
import 'package:note_scan/domain/usecases/editing/reprocess_page.dart';
import 'package:note_scan/domain/usecases/editing/rotate_page.dart';
import 'package:note_scan/domain/usecases/export/export_document.dart';
import 'package:note_scan/domain/usecases/folders/create_folder.dart';

import '../../helpers/fake_storage.dart';
import '../../helpers/sample_data.dart';
import 'mocks.dart';

void main() {
  late MockDocumentRepository repo;
  late MockFolderRepository folders;
  late MockImageProcessor processor;
  late MockPdfService pdf;
  late FakeStorage storage;

  setUpAll(() {
    registerFallbacks();
    registerFallbackValue(Sample.page('x'));
  });

  setUp(() {
    repo = MockDocumentRepository();
    folders = MockFolderRepository();
    processor = MockImageProcessor();
    pdf = MockPdfService();
    storage = FakeStorage();
  });

  group('RenameDocument', () {
    test('trims and forwards', () async {
      when(() => repo.rename(any(), any())).thenAnswer((_) async => const Result.ok(null));
      expect((await RenameDocument(repo)('d', '  New  ')).isOk, isTrue);
      verify(() => repo.rename('d', 'New')).called(1);
    });

    test('rejects an empty name', () async {
      final r = await RenameDocument(repo)('d', '   ');
      expect(r.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => repo.rename(any(), any()));
    });
  });

  group('CreateFolder', () {
    test('rejects an empty name', () async {
      expect((await CreateFolder(folders)('  ')).failureOrNull, isA<ValidationFailure>());
    });

    test('creates with the trimmed name', () async {
      final folder = Folder(id: 'f', name: 'Work', createdAt: Sample.day);
      when(() => folders.create(any(), parentId: any(named: 'parentId'))).thenAnswer((_) async => Result.ok(folder));
      expect((await CreateFolder(folders)(' Work '))   .valueOrNull, folder);
      verify(() => folders.create('Work', parentId: null)).called(1);
    });
  });

  group('ReorderPages', () {
    test('accepts a permutation', () async {
      when(() => repo.getDocument('doc-1')).thenAnswer((_) async => Result.ok(Sample.document(pageCount: 3)));
      when(() => repo.reorderPages(any(), any())).thenAnswer((_) async => const Result.ok(null));
      final ids = ['doc-1-p2', 'doc-1-p0', 'doc-1-p1'];
      expect((await ReorderPages(repo)('doc-1', ids)).isOk, isTrue);
      verify(() => repo.reorderPages('doc-1', ids)).called(1);
    });

    test('rejects missing, extra or unknown ids', () async {
      when(() => repo.getDocument('doc-1')).thenAnswer((_) async => Result.ok(Sample.document(pageCount: 2)));
      final useCase = ReorderPages(repo);
      expect((await useCase('doc-1', ['doc-1-p0'])).failureOrNull, isA<ValidationFailure>());
      expect((await useCase('doc-1', ['doc-1-p0', 'zzz'])).failureOrNull, isA<ValidationFailure>());
      verifyNever(() => repo.reorderPages(any(), any()));
    });
  });

  group('RotatePage', () {
    test('adds 90 degrees and wraps at 360', () async {
      final page = Sample.page('p').copyWith(rotation: 270);
      when(() => repo.getPage('p')).thenAnswer((_) async => Result.ok(page));
      when(() => repo.updatePage(any())).thenAnswer((_) async => const Result.ok(null));
      when(() => processor.process(
            originalPath: any(named: 'originalPath'),
            outputPath: any(named: 'outputPath'),
            filter: any(named: 'filter'),
            rotation: any(named: 'rotation'),
            crop: any(named: 'crop'),
          )).thenAnswer((_) async => const Result.ok(null));
      when(() => processor.createThumbnail(sourcePath: any(named: 'sourcePath'), outputPath: any(named: 'outputPath')))
          .thenAnswer((_) async => const Result.ok(null));

      final result = await RotatePage(repo, ReprocessPage(repo, processor))('p');
      expect(result.valueOrNull!.rotation, 0);
      verify(() => repo.updatePage(any())).called(1);
    });

    test('returns NotFound when the page is missing', () async {
      when(() => repo.getPage('p')).thenAnswer((_) async => const Result.err(NotFoundFailure('x')));
      final result = await RotatePage(repo, ReprocessPage(repo, processor))('p');
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });
  });

  group('ExportDocument', () {
    late ExportDocument export;

    setUp(() {
      export = ExportDocument(repo, storage, processor, pdf);
      when(() => repo.getDocument('doc-1')).thenAnswer((_) async => Result.ok(Sample.document(name: 'Math: Notes', pageCount: 3)));
      when(() => pdf.buildPdf(
            imagePaths: any(named: 'imagePaths'),
            outputPath: any(named: 'outputPath'),
            pageSize: any(named: 'pageSize'),
            quality: any(named: 'quality'),
          )).thenAnswer((_) async => const Result.ok(null));
      when(() => processor.convert(
            sourcePath: any(named: 'sourcePath'),
            outputPath: any(named: 'outputPath'),
            format: any(named: 'format'),
            quality: any(named: 'quality'),
          )).thenAnswer((_) async => const Result.ok(null));
    });

    test('pdf builds one file from all pages', () async {
      final paths = (await export('doc-1', const ExportOptions())).valueOrNull!;
      expect(paths.single, endsWith('Math_ Notes.pdf'));
      final captured = verify(() => pdf.buildPdf(
            imagePaths: captureAny(named: 'imagePaths'),
            outputPath: any(named: 'outputPath'),
            pageSize: any(named: 'pageSize'),
            quality: any(named: 'quality'),
          )).captured.single as List<String>;
      expect(captured.length, 3);
    });

    test('png creates one numbered file per page', () async {
      final paths = (await export('doc-1', const ExportOptions(format: ExportFormat.png))).valueOrNull!;
      expect(paths.length, 3);
      expect(paths.first, endsWith('_1.png'));
    });

    test('a range of one page gives a plain file name', () async {
      final paths = (await export('doc-1', const ExportOptions(format: ExportFormat.jpg, pageRange: PageRange.single(2)))).valueOrNull!;
      expect(paths.single, endsWith('Math_ Notes.jpg'));
    });

    test('a range outside the document is rejected', () async {
      final r = await export('doc-1', const ExportOptions(pageRange: PageRange(7, 9)));
      expect(r.failureOrNull, isA<ValidationFailure>());
    });
  });
}
