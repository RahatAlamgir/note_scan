import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/data/pptx/model/slide_model.dart';
import 'package:note_scan/data/pptx/paint/slide_renderer.dart';
import 'package:note_scan/data/pptx/pptx_reader.dart';
import 'package:note_scan/data/docx/model/blocks.dart';
import 'package:note_scan/data/docx/model/inlines.dart';

import '../../helpers/load_docx_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bytes = File('test/fixtures/pptx/sample.pptx').readAsBytesSync();

  String textOf(SlideNode n) => n is ShapeNode
      ? n.text
            .whereType<ParagraphBlock>()
            .map(
              (p) =>
                  p.inlines.whereType<TextInline>().map((t) => t.text).join(),
            )
            .join('\n')
      : '';

  test('reads size and skips the hidden slide', () {
    final p = const PptxReader().read(bytes);
    expect(p.width, closeTo(960, 0.01));
    expect(p.height, closeTo(540, 0.01));
    expect(p.slides, hasLength(3));
    expect(p.slides.map((s) => s.number), [1, 2, 3]);
  });

  test('placeholders inherit position, size and colour from the master', () {
    final p = const PptxReader().read(bytes);
    final title = p.slides[0].nodes.whereType<ShapeNode>().firstWhere(
      (n) => textOf(n) == 'Quarterly Review',
    );
    expect(title.x, closeTo(66, 0.1)); // 838200 EMU
    expect(title.anchor, 'ctr');
    final run =
        ((title.text.first as ParagraphBlock).inlines.first as TextInline)
            .props;
    expect(run.size, 44);
    expect(run.bold, isTrue);
    expect(run.color, 0xFF1F3864); // tx2 -> dk2 through the colour map
  });

  test('master shapes come first and bullets are resolved', () {
    final p = const PptxReader().read(bytes);
    final nodes = p.slides[1].nodes;
    expect(nodes.first, isA<ShapeNode>()); // the accent bar of the master
    final body = nodes.whereType<ShapeNode>().firstWhere(
      (n) => textOf(n).contains('Revenue grew'),
    );
    final paras = body.text.whereType<ParagraphBlock>().toList();
    expect(paras[0].label, '•');
    expect(paras[1].label, '–');
    expect(paras[1].props.left, closeTo(54, 0.01));
    expect(paras[4].label, '1.');
    expect(paras[6].label, '3.');
    expect(nodes.whereType<PictureNode>(), hasLength(1));
  });

  test('table, group and unsupported chart', () {
    final p = const PptxReader().read(bytes);
    final nodes = p.slides[2].nodes;
    final table = nodes.whereType<TableNode>().single.table;
    expect(table.rows, hasLength(4));
    expect(
      table.rows.first.cells.first.shade,
      0xFF4472C4,
    ); // header row = accent1
    final a = nodes.whereType<ShapeNode>().firstWhere((n) => textOf(n) == 'A');
    final b = nodes.whereType<ShapeNode>().firstWhere((n) => textOf(n) == 'B');
    expect(b.x - a.x, closeTo(2 * 1100000 / 12700, 0.01)); // group is scaled 2x
    expect(
      nodes.whereType<ShapeNode>().any((n) => textOf(n).contains('Chart')),
      isTrue,
    );
  });

  test('rejects a file that is not a presentation', () {
    expect(
      () => const PptxReader().read(
        File('test/fixtures/docx/sample.docx').readAsBytesSync(),
      ),
      throwsFormatException,
    );
  });

  testWidgets('renders every slide to a picture', (tester) async {
    await tester.runAsync(loadDocxFonts);
    final p = const PptxReader().read(bytes);
    final out = Directory('build/pptx_test_out')..createSync(recursive: true);
    final paths = await tester.runAsync(
      () => const SlideRenderer().renderToFiles(p, out.path, maxSide: 1600),
    );
    expect(paths, hasLength(3));
    for (final f in paths!) {
      expect(File(f).readAsBytesSync().take(4).toList(), [
        0x89,
        0x50,
        0x4E,
        0x47,
      ]);
    }
  });
}
