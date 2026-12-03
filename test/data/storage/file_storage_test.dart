import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/data/storage/file_storage.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late FileStorage storage;

  setUp(() {
    root = Directory.systemTemp.createTempSync('notescan_storage_');
    storage = FileStorage(() async => root);
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('documentDir creates scans/{id}', () async {
    final dir = (await storage.documentDir('d1')).valueOrNull!;
    expect(Directory(dir).existsSync(), isTrue);
    expect(dir, endsWith(p.join('scans', 'd1')));
  });

  test('copyFile copies and deleteFile removes (missing file is fine)', () async {
    final src = File(p.join(root.path, 'src.txt'))..writeAsStringSync('hello');
    final dest = p.join(root.path, 'scans', 'd1', 'copy.txt');
    expect((await storage.copyFile(src.path, dest)).isOk, isTrue);
    expect(File(dest).readAsStringSync(), 'hello');
    expect((await storage.deleteFile(dest)).isOk, isTrue);
    expect(File(dest).existsSync(), isFalse);
    expect((await storage.deleteFile(dest)).isOk, isTrue);
  });

  test('copyFile of a missing source fails', () async {
    final r = await storage.copyFile(p.join(root.path, 'nope.jpg'), p.join(root.path, 'x.jpg'));
    expect(r.isErr, isTrue);
  });

  test('deleteDocumentDir, scansSize and clearExports', () async {
    final dir = (await storage.documentDir('d1')).valueOrNull!;
    File(p.join(dir, 'a.bin')).writeAsBytesSync(List.filled(100, 1));
    expect((await storage.scansSize()).valueOrNull, 100);

    final exports = (await storage.exportsDir()).valueOrNull!;
    File(p.join(exports, 'e.pdf')).writeAsBytesSync([1]);
    await storage.clearExports();
    expect(Directory(exports).existsSync(), isFalse);

    await storage.deleteDocumentDir('d1');
    expect(Directory(dir).existsSync(), isFalse);
    expect((await storage.scansSize()).valueOrNull, 0);
  });
}
