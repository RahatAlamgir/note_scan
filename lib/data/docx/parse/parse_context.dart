import 'package:xml/xml.dart';

import '../model/blocks.dart';
import '../model/para_props.dart';
import '../model/run_props.dart';
import 'docx_package.dart';
import 'numbering_parser.dart';
import 'prop_parsers.dart';
import 'styles_parser.dart';
import 'theme_parser.dart';

/// Everything the parsers need to know about the file being read.
class ParseContext {
  ParseContext({required this.package, required this.styles, required this.numbering, required this.theme, required this.props});

  final DocxPackage package;
  final StyleSheet styles;
  final Numbering numbering;
  final DocxTheme theme;
  final PropParsers props;

  /// Relationships of the part being read (changes for headers / footers).
  Map<String, DocxRel> rels = const {};

  /// Parses the paragraphs / tables inside an element (set by the body parser;
  /// used for text inside shapes).
  List<Block> Function(XmlElement container) parseBlocks = (_) => const [];
}

/// Formatting that a table style gives to its cell contents.
class TableTextStyle {
  const TableTextStyle({this.para = const ParaProps(), this.run = const RunProps()});

  final ParaProps para;
  final RunProps run;
}
