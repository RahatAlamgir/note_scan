import 'package:xml/xml.dart';

import '../model/blocks.dart';
import 'paragraph_parser.dart';
import 'parse_context.dart';
import 'table_parser.dart';

/// Reads the block content (paragraphs and tables) of a body, header, footer or cell.
class BodyParser {
  BodyParser(this.ctx) : _paragraphs = ParagraphParser(ctx) {
    _tables = TableParser(ctx, (cell, style) => blocks(cell, table: style));
    ctx.parseBlocks = (e) => blocks(e);
  }

  final ParseContext ctx;
  final ParagraphParser _paragraphs;
  late final TableParser _tables;

  /// Parses the children of [container] in order.
  List<Block> blocks(XmlElement container, {TableTextStyle table = const TableTextStyle()}) {
    final out = <Block>[];
    for (final e in container.childElements) {
      _one(e, out, table);
    }
    return out;
  }

  /// Blocks of a single element (paragraph, table or content control).
  List<Block> element(XmlElement e) {
    final out = <Block>[];
    _one(e, out, const TableTextStyle());
    return out;
  }

  /// One element, including content controls (`w:sdt`) that wrap blocks.
  void _one(XmlElement e, List<Block> out, TableTextStyle table) {
    switch (e.name.local) {
      case 'p':
        out.add(_paragraphs.parse(e, table: table));
      case 'tbl':
        out.add(_tables.parse(e));
      case 'sdt':
        final content = e.childElements.where((c) => c.name.local == 'sdtContent').firstOrNull;
        if (content != null) {
          for (final c in content.childElements) {
            _one(c, out, table);
          }
        }
    }
  }

  /// Parses one paragraph element.
  ParagraphBlock paragraph(XmlElement p) => _paragraphs.parse(p);
}
