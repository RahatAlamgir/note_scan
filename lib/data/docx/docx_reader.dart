import 'dart:typed_data';

import 'model/blocks.dart';
import 'model/docx_document.dart';
import 'parse/body_parser.dart';
import 'parse/docx_package.dart';
import 'parse/numbering_parser.dart';
import 'parse/parse_context.dart';
import 'parse/prop_parsers.dart';
import 'parse/section_parser.dart';
import 'parse/styles_parser.dart';
import 'parse/theme_parser.dart';
import 'parse/xml_helpers.dart';

/// Reads a .docx file into a [DocxDocument]. Throws [FormatException] when
/// the bytes are not a Word file.
class DocxReader {
  const DocxReader();

  DocxDocument read(Uint8List bytes) {
    final package = DocxPackage.open(bytes);
    final docRels = package.rels('word/document.xml');
    final themePath = docRels.values.where((r) => r.type.endsWith('/theme')).map((r) => r.target).firstOrNull ?? 'word/theme/theme1.xml';
    final theme = DocxTheme.parse(package.xml(themePath));
    final props = PropParsers(theme);
    final ctx = ParseContext(
      package: package,
      styles: StyleSheet.parse(package.xml('word/styles.xml'), props),
      numbering: Numbering.parse(package.xml('word/numbering.xml'), props),
      theme: theme,
      props: props,
    )..rels = docRels;

    final body = package.xml('word/document.xml')!.rootElement.child('body');
    if (body == null) throw const FormatException('No body');
    final parser = BodyParser(ctx);

    final sections = <DocxSection>[];
    var pending = <Block>[];
    HeaderFooter? header, footer, firstHeader, firstFooter;

    void close(SectionInfo info) {
      final bodyRels = ctx.rels;
      header = _part(info.headerIds['default'], ctx, docRels, header);
      footer = _part(info.footerIds['default'], ctx, docRels, footer);
      firstHeader = _part(info.headerIds['first'], ctx, docRels, firstHeader);
      firstFooter = _part(info.footerIds['first'], ctx, docRels, firstFooter);
      ctx.rels = bodyRels;
      sections.add(
        DocxSection(
          setup: info.setup,
          blocks: pending,
          header: header,
          footer: footer,
          firstHeader: info.setup.titlePage ? firstHeader : null,
          firstFooter: info.setup.titlePage ? firstFooter : null,
          continuous: info.continuous,
        ),
      );
      pending = <Block>[];
    }

    final all = body.childElements.toList();
    for (final e in all) {
      switch (e.name.local) {
        case 'sectPr':
          close(parseSectPr(e));
        case 'p':
          pending.add(parser.paragraph(e));
          final sect = e.child('pPr')?.child('sectPr');
          if (sect != null) close(parseSectPr(sect));
        default:
          pending.addAll(parser.element(e));
      }
    }
    if (pending.isNotEmpty || sections.isEmpty) close(const SectionInfo(setup: PageSetup(), continuous: false));
    return DocxDocument(sections);
  }

  static HeaderFooter? _part(String? id, ParseContext ctx, Map<String, DocxRel> docRels, HeaderFooter? inherited) {
    if (id == null) return inherited;
    return readHeaderFooter(id, ctx, docRels, () => BodyParser(ctx)) ?? inherited;
  }
}
