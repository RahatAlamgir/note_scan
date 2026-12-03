import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/data/database/app_database.dart';
import 'package:note_scan/data/repositories/document_repository_impl.dart';
import 'package:note_scan/data/repositories/folder_repository_impl.dart';
import 'package:note_scan/data/repositories/settings_repository_impl.dart';
import 'package:note_scan/domain/entities/app_settings.dart';
import 'package:note_scan/domain/enums/app_theme_mode.dart';
import 'package:note_scan/domain/enums/page_size.dart';
import 'package:note_scan/domain/enums/sort_option.dart';

import '../../helpers/fake_storage.dart';
import '../../helpers/sample_data.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  group('FolderRepositoryImpl', () {
    late FolderRepositoryImpl folders;
    late DocumentRepositoryImpl docs;
    var n = 0;

    setUp(() {
      n = 0;
      folders = FolderRepositoryImpl(db, newId: () => 'f${n++}');
      docs = DocumentRepositoryImpl(db, FakeStorage());
    });

    test('create, rename and list with document counts', () async {
      final folder = (await folders.create('Work')).valueOrNull!;
      await folders.rename(folder.id, 'Office');
      await docs.createDocument(Sample.document(id: 'a', folderId: folder.id));
      await docs.createDocument(Sample.document(id: 'b', folderId: folder.id));
      final list = await folders.watchFolders().first;
      expect(list.single.name, 'Office');
      expect(list.single.documentCount, 2);
    });

    test('deleting a folder keeps its documents', () async {
      final folder = (await folders.create('Work')).valueOrNull!;
      await docs.createDocument(Sample.document(id: 'a', folderId: folder.id));
      expect((await folders.delete(folder.id)).isOk, isTrue);
      expect(await folders.watchFolders().first, isEmpty);
      final doc = (await docs.getDocument('a')).valueOrNull!;
      expect(doc.folderId, isNull);
    });
  });

  group('SettingsRepositoryImpl', () {
    test('returns defaults when nothing is saved', () async {
      final s = await SettingsRepositoryImpl(db).load();
      expect(s.themeMode, AppThemeMode.system);
      expect(s.exportQuality, 85);
    });

    test('saves and loads every field', () async {
      final repo = SettingsRepositoryImpl(db);
      const saved = AppSettings(
        themeMode: AppThemeMode.dark,
        exportQuality: 60,
        defaultPageSize: PageSize.letter,
        sort: SortOption.nameAz,
        gridView: true,
      );
      await repo.save(saved);
      final loaded = await repo.load();
      expect(loaded.themeMode, AppThemeMode.dark);
      expect(loaded.exportQuality, 60);
      expect(loaded.defaultPageSize, PageSize.letter);
      expect(loaded.sort, SortOption.nameAz);
      expect(loaded.gridView, isTrue);
    });
  });
}
