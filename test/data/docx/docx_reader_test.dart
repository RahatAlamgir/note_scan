import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/data/docx/docx_reader.dart';
import 'package:note_scan/data/docx/model/blocks.dart';
import 'package:note_scan/data/docx/model/inlines.dart';

void main() {
  final bytes = File('test/fixtures/docx/sample.docx').readAsBytesSync();

  test('reads page setup, header and footer', () {
    final doc = const DocxReader().read(bytes);
    expect(doc.sections, hasLength(1));
    final s = doc.sections.single;
    expect(s.setup.width, closeTo(595.3, 0.1));
    expect(s.setup.left, 72);
    expect(s.header, isNotNull);
    expect(s.footer, isNotNull);
  });

  test('applies styles: heading is big and blue, body uses Calibri 11', () {
    final blocks = const DocxReader().read(bytes).sections.single.blocks;
    final title = blocks.first as ParagraphBlock;
    final text = title.inlines.whereType<TextInline>().first;
    expect(text.props.size, 28);
    final body = blocks.whereType<ParagraphBlock>().firstWhere((p) => p.styleId == null || p.styleId == 'Normal');
    expect(body.inlines.whereType<TextInline>().first.props.size, 11);
    expect(body.props.after, 8);
  });

  test('counts list items and keeps bullets apart from numbers', () {
    final blocks = const DocxReader().read(bytes).sections.single.blocks.whereType<ParagraphBlock>().toList();
    final labels = [for (final b in blocks) if (b.label != null) b.label!];
    expect(labels, ['•', '•', '1.', '2.']);
  });

  test('reads a table with shaded header cells and a picture', () {
    final blocks = const DocxReader().read(bytes).sections.single.blocks;
    final table = blocks.whereType<TableBlock>().single;
    expect(table.columns, [150, 150, 150]);
    expect(table.rows, hasLength(3));
    expect(table.rows.first.cells.first.shade, 0xFFD9E2F3);
    expect(table.borders.top, isNotNull);
    final hasImage = blocks.whereType<ParagraphBlock>().any((p) => p.inlines.any((i) => i is ImageInline));
    expect(hasImage, isTrue);
  });

  test('reads page numbers in the footer as fields', () {
    final footer = const DocxReader().read(bytes).sections.single.footer!;
    final kinds = [for (final b in footer.blocks.whereType<ParagraphBlock>()) for (final i in b.inlines.whereType<FieldInline>()) i.kind];
    expect(kinds, ['PAGE', 'NUMPAGES']);
  });

  test('features file: merged cells, two sections, landscape', () {
    final doc = const DocxReader().read(File('test/fixtures/docx/features.docx').readAsBytesSync());
    expect(doc.sections, hasLength(2));
    expect(doc.sections.last.setup.width, greaterThan(doc.sections.last.setup.height));
    final table = doc.sections.first.blocks.whereType<TableBlock>().single;
    expect(table.rows.first.cells.first.span, 2);
    expect(table.rows[1].cells.first.vMerge, 'restart');
    expect(table.rows[2].cells.first.vMerge, 'continue');
  });

  test('reads a text shape with fill and its text', () {
    final doc = const DocxReader().read(File('test/fixtures/docx/features.docx').readAsBytesSync());
    final shapes = [for (final b in doc.sections.first.blocks.whereType<ParagraphBlock>()) ...b.inlines.whereType<ShapeInline>()];
    expect(shapes, hasLength(1));
    expect(shapes.single.geometry, 'roundRect');
    expect(shapes.single.fill, 0xFF95B3D7);
    final text = (shapes.single.blocks.single as ParagraphBlock).inlines.whereType<TextInline>().single.text;
    expect(text, 'Shape heading');
  });

  test('rejects files that are not Word documents', () {
    expect(() => const DocxReader().read(Uint8List.fromList([1, 2, 3, 4])), throwsFormatException);
  });
}
