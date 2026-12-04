import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/data/docx/docx_reader.dart';
import 'package:note_scan/data/docx/paint/page_renderer.dart';

import '../../helpers/load_docx_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final name in ['sample', 'features']) {
    testWidgets('$name.docx renders to page pictures', (tester) async {
      await tester.runAsync(loadDocxFonts);
      final path = 'test/fixtures/docx/$name.docx';
      final bytes = File(path).readAsBytesSync();
      final doc = const DocxReader().read(bytes);
      expect(doc.sections, isNotEmpty);
      final out = Directory('build/docx_test_out/$name')..createSync(recursive: true);
      final paths = await tester.runAsync(() => const PageRenderer().renderToFiles(doc, out.path, maxSide: 1400));
      expect(paths, hasLength(name == 'sample' ? 2 : 2));
      for (final path in paths!) {
        final head = File(path).readAsBytesSync().take(4).toList();
        expect(head, [0x89, 0x50, 0x4E, 0x47]); // PNG
      }
    });
  }
}
