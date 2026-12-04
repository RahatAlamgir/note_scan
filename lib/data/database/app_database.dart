import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/enums/page_filter.dart';
import 'daos/document_dao.dart';
import 'daos/folder_dao.dart';
import 'daos/settings_dao.dart';
import 'tables/documents_table.dart';
import 'tables/folders_table.dart';
import 'tables/pages_table.dart';
import 'tables/settings_table.dart';
import 'tables/tags_table.dart';

part 'app_database.g.dart';

/// The SQLite database (file `notescan.sqlite`).
@DriftDatabase(
  tables: [Documents, Pages, Folders, Tags, DocumentTags, AppSettingsTable],
  daos: [DocumentDao, FolderDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// In-memory database for tests.
  AppDatabase.inMemory() : super(NativeDatabase.memory());

  /// Opens (or creates) the database file at [file], off the UI thread.
  factory AppDatabase.file(File file) => AppDatabase(NativeDatabase.createInBackground(file));

  /// The real database: `notescan.sqlite` in the app documents folder. The
  /// file is only opened when the first query runs.
  factory AppDatabase.onDevice() {
    return AppDatabase(LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(File(p.join(dir.path, 'notescan.sqlite')));
    }));
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // v2: pages remember how strong their filter is.
          if (from < 2) await m.addColumn(pages, pages.filterAmount);
        },
        beforeOpen: (details) async {
          // Needed for cascade / set-null deletes.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
