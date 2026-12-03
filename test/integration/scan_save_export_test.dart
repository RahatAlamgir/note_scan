import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:note_scan/app/providers/data_providers.dart';
import 'package:note_scan/app/providers/usecase_providers.dart';
import 'package:note_scan/data/database/app_database.dart';
import 'package:note_scan/data/storage/file_storage.dart';
import 'package:note_scan/domain/entities/export_options.dart';
import 'package:note_scan/domain/entities/page_draft.dart';
import 'package:note_scan/domain/enums/export_format.dart';
import 'package:note_scan/domain/enums/page_filter.dart';
import 'package:path/path.dart' as p;

/// Whole flow on real files and a real (in-memory) database, no mocks:
/// scanned pages -> save document -> read it back -> export PDF and PNG -> delete.
void main() {
  late Directory root;
  late AppDatabase db;
  late ProviderContainer c;

  String makeImage(String name) {
    final image = img.Image(width: 300, height: 400);
    for (final px in image) {
      px
        ..r = 200
        ..g = px.y % 255
        ..b = 100;
    }
    final path = p.join(root.path, name);
    File(path).writeAsBytesSync(img.encodeJpg(image));
    return path;
  }

  setUp(() {
    root = Directory.systemTemp.createTempSync('notescan_e2e_');
    db = AppDatabase.inMemory();
    c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      storageServiceProvider.overrideWithValue(FileStorage(() async => root)),
    ]);
  });

  tearDown(() async {
    c.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await db.close();
    root.deleteSync(recursive: true);
  });

  test('scan -> save -> export PDF/PNG -> delete', () async {
    final drafts = [
      PageDraft(sourcePath: makeImage('a.jpg'), filter: PageFilter.blackAndWhite),
      PageDraft(sourcePath: makeImage('b.jpg'), rotation: 90),
    ];

    final saved = (await c.read(saveDocumentProvider)(pages: drafts, name: 'Maths')).valueOrNull!;
    expect(saved.name, 'Maths');
    expect(saved.pageCount, 2);

    final pages = (await c.read(documentRepositoryProvider).getDocument(saved.id)).valueOrNull!.pages;
    expect(pages, hasLength(2));
    for (final page in pages) {
      expect(File(page.originalPath).existsSync(), isTrue, reason: 'original is kept');
      expect(File(page.processedPath).existsSync(), isTrue, reason: 'edited page exists');
    }

    final pdf = (await c.read(exportDocumentProvider)(saved.id, const ExportOptions())).valueOrNull!;
    expect(pdf, hasLength(1));
    expect(File(pdf.single).readAsBytesSync().take(4), '%PDF'.codeUnits);

    final png = (await c.read(exportDocumentProvider)(saved.id, const ExportOptions(format: ExportFormat.png))).valueOrNull!;
    expect(png, hasLength(2));
    expect(File(png.first).readAsBytesSync().take(4), [0x89, 0x50, 0x4E, 0x47]);

    expect((await c.read(deleteDocumentProvider)([saved.id])).isOk, isTrue);
    expect(File(pages.first.originalPath).existsSync(), isFalse, reason: 'files are removed with the document');
  });
}
