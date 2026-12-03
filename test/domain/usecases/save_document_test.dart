import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/core/utils/result.dart';
import 'package:note_scan/domain/entities/document.dart';
import 'package:note_scan/domain/entities/page_draft.dart';
import 'package:note_scan/domain/usecases/documents/build_pages.dart';
import 'package:note_scan/domain/usecases/documents/save_document.dart';

import '../../helpers/fake_storage.dart';
import '../../helpers/sample_data.dart';
import 'mocks.dart';

void main() {
  late MockDocumentRepository repo;
  late MockImageProcessor processor;
  late FakeStorage storage;
  late SaveDocument save;
  var counter = 0;

  setUpAll(() {
    registerFallbacks();
    registerFallbackValue(Sample.document());
  });

  setUp(() {
    counter = 0;
    repo = MockDocumentRepository();
    processor = MockImageProcessor();
    storage = FakeStorage();
    when(() => processor.process(
          originalPath: any(named: 'originalPath'),
          outputPath: any(named: 'outputPath'),
          filter: any(named: 'filter'),
          rotation: any(named: 'rotation'),
          crop: any(named: 'crop'),
        )).thenAnswer((_) async => const Result.ok(null));
    when(() => processor.createThumbnail(
          sourcePath: any(named: 'sourcePath'),
          outputPath: any(named: 'outputPath'),
        )).thenAnswer((_) async => const Result.ok(null));
    when(() => repo.createDocument(any())).thenAnswer((_) async => const Result.ok(null));
    save = SaveDocument(
      repo,
      storage,
      BuildPages(storage, processor, newId: () => 'p${counter++}'),
      clock: () => DateTime(2026, 12, 3),
      newId: () => 'doc-1',
    );
  });

  const drafts = [PageDraft(sourcePath: '/tmp/a.jpg'), PageDraft(sourcePath: '/tmp/b.png')];

  test('saves a document with a default name and ordered pages', () async {
    final result = await save(pages: drafts);
    final doc = result.valueOrNull!;
    expect(doc.name, 'Scan 03-12-2026');
    expect(doc.pages.map((p) => p.index), [0, 1]);
    expect(doc.pages.map((p) => p.id), ['p0', 'p1']);
    expect(doc.pages[1].originalPath, endsWith('original_p1.png'));
    verify(() => repo.createDocument(any())).called(1);
  });

  test('uses the trimmed name and folder', () async {
    final doc = (await save(pages: drafts, name: '  Invoice  ', folderId: 'f1')).valueOrNull!;
    expect(doc.name, 'Invoice');
    expect(doc.folderId, 'f1');
  });

  test('rejects an empty page list', () async {
    final result = await save(pages: const []);
    expect(result.failureOrNull, isA<ValidationFailure>());
    verifyNever(() => repo.createDocument(any()));
  });

  test('cleans up when copying a page fails', () async {
    storage.failCopyAfter = 1;
    final result = await save(pages: drafts);
    expect(result.failureOrNull, isA<StorageFailure>());
    expect(storage.deletedDirs, ['doc-1']);
    verifyNever(() => repo.createDocument(any()));
  });

  test('removes files when the database insert fails', () async {
    when(() => repo.createDocument(any())).thenAnswer((_) async => const Result.err(DatabaseFailure('nope')));
    final result = await save(pages: drafts);
    expect(result.failureOrNull, isA<DatabaseFailure>());
    expect(storage.deletedDirs, ['doc-1']);
  });

  test('image processing failure is returned', () async {
    when(() => processor.process(
          originalPath: any(named: 'originalPath'),
          outputPath: any(named: 'outputPath'),
          filter: any(named: 'filter'),
          rotation: any(named: 'rotation'),
          crop: any(named: 'crop'),
        )).thenAnswer((_) async => const Result.err(ImageFailure('bad image')));
    final result = await save(pages: drafts);
    expect(result.failureOrNull, isA<ImageFailure>());
    expect(storage.files, isEmpty);
  });

  test('defaultName formats the date', () {
    expect(SaveDocument.defaultName(DateTime(2026, 1, 5)), 'Scan 05-01-2026');
  });

  test('returned document is a Document', () async {
    expect((await save(pages: drafts)).valueOrNull, isA<Document>());
  });
}
