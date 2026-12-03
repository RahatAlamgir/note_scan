import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/core/errors/failures.dart';
import 'package:note_scan/data/database/app_database.dart';
import 'package:note_scan/data/repositories/document_repository_impl.dart';
import 'package:note_scan/domain/enums/page_filter.dart';
import 'package:note_scan/domain/enums/sort_option.dart';

import '../../helpers/fake_storage.dart';
import '../../helpers/sample_data.dart';

void main() {
  late AppDatabase db;
  late FakeStorage storage;
  late DocumentRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.inMemory();
    storage = FakeStorage();
    repo = DocumentRepositoryImpl(db, storage, clock: () => DateTime(2026, 12, 4));
  });

  tearDown(() => db.close());

  Future<void> add(String id, String name, {int pages = 2, DateTime? at, String? folderId}) async {
    final r = await repo.createDocument(Sample.document(id: id, name: name, pageCount: pages, createdAt: at, folderId: folderId));
    expect(r.isOk, isTrue, reason: r.failureOrNull?.message);
  }

  test('create then get returns the document with ordered pages', () async {
    await add('d1', 'Math Notes', pages: 3);
    final doc = (await repo.getDocument('d1')).valueOrNull!;
    expect(doc.name, 'Math Notes');
    expect(doc.pages.map((p) => p.index), [0, 1, 2]);
    expect(doc.pages.first.filter, PageFilter.original);
  });

  test('getDocument of a missing id is NotFound', () async {
    expect((await repo.getDocument('nope')).failureOrNull, isA<NotFoundFailure>());
  });

  test('watchDocuments sorts by newest, oldest, name and page count', () async {
    await add('a', 'Beta', pages: 1, at: DateTime(2026, 1, 1));
    await add('b', 'Alpha', pages: 3, at: DateTime(2026, 2, 1));
    await add('c', 'Gamma', pages: 2, at: DateTime(2026, 3, 1));

    Future<List<String>> ids(SortOption s) async => (await repo.watchDocuments(sort: s).first).map((d) => d.id).toList();
    expect(await ids(SortOption.newestFirst), ['c', 'b', 'a']);
    expect(await ids(SortOption.oldestFirst), ['a', 'b', 'c']);
    expect(await ids(SortOption.nameAz), ['b', 'a', 'c']);
    expect(await ids(SortOption.pageCount), ['b', 'c', 'a']);
  });

  test('search matches names case-insensitively and treats % literally', () async {
    await add('a', 'Math Notes');
    await add('b', '100% Done');
    expect((await repo.watchDocuments(query: 'math').first).map((d) => d.id), ['a']);
    expect((await repo.watchDocuments(query: '%').first).map((d) => d.id), ['b']);
    expect(await repo.watchDocuments(query: 'zzz').first, isEmpty);
  });

  test('rename updates the name', () async {
    await add('a', 'Old');
    await repo.rename('a', 'New');
    expect((await repo.getDocument('a')).valueOrNull!.name, 'New');
  });

  test('delete removes the document, its pages and its files', () async {
    await add('a', 'Doc');
    expect((await repo.delete('a')).isOk, isTrue);
    expect((await repo.getDocument('a')).isErr, isTrue);
    expect(storage.deletedDirs, contains('a'));
  });

  test('moveToFolder sets and clears the folder', () async {
    await db.folderDao.insertFolder(FoldersCompanion.insert(id: 'f1', name: 'Work', createdAt: DateTime(2026)));
    await add('a', 'Doc');
    await repo.moveToFolder(['a'], 'f1');
    expect((await repo.getDocument('a')).valueOrNull!.folderId, 'f1');
    expect((await repo.watchDocuments(folderId: 'f1').first).length, 1);
    await repo.moveToFolder(['a'], null);
    expect((await repo.getDocument('a')).valueOrNull!.folderId, isNull);
  });

  test('addPages appends, deletePage reindexes, reorder sets the order', () async {
    await add('d', 'Doc', pages: 2);
    await repo.addPages('d', [Sample.page('new', documentId: 'd', index: 2)]);
    var doc = (await repo.getDocument('d')).valueOrNull!;
    expect(doc.pages.map((p) => p.id), ['d-p0', 'd-p1', 'new']);

    await repo.deletePage('d-p0');
    doc = (await repo.getDocument('d')).valueOrNull!;
    expect(doc.pages.map((p) => p.id), ['d-p1', 'new']);
    expect(doc.pages.map((p) => p.index), [0, 1]);

    await repo.reorderPages('d', ['new', 'd-p1']);
    doc = (await repo.getDocument('d')).valueOrNull!;
    expect(doc.pages.map((p) => p.id), ['new', 'd-p1']);
  });

  test('updatePage saves edit parameters', () async {
    await add('d', 'Doc', pages: 1);
    final page = (await repo.getPage('d-p0')).valueOrNull!;
    await repo.updatePage(page.copyWith(filter: PageFilter.blackAndWhite, rotation: 90));
    final saved = (await repo.getPage('d-p0')).valueOrNull!;
    expect(saved.filter, PageFilter.blackAndWhite);
    expect(saved.rotation, 90);
  });

  test('watchDocument emits null after deletion', () async {
    await add('a', 'Doc');
    expect((await repo.watchDocument('a').first)?.id, 'a');
    await repo.delete('a');
    expect(await repo.watchDocument('a').first, isNull);
  });
}
