import 'blocks.dart';

/// Page size and margins of a section, in points.
class PageSetup {
  const PageSetup({
    this.width = 595.3,
    this.height = 841.9,
    this.top = 72,
    this.bottom = 72,
    this.left = 72,
    this.right = 72,
    this.header = 36,
    this.footer = 36,
    this.titlePage = false,
  });

  final double width, height, top, bottom, left, right, header, footer;

  /// A different first page header / footer is used.
  final bool titlePage;

  double get contentWidth => width - left - right;
}

/// Header or footer content of a section.
class HeaderFooter {
  const HeaderFooter(this.blocks);

  final List<Block> blocks;
}

/// One section: a run of body blocks with its own page setup.
class DocxSection {
  const DocxSection({
    required this.setup,
    required this.blocks,
    this.header,
    this.footer,
    this.firstHeader,
    this.firstFooter,
    this.continuous = false,
  });

  final PageSetup setup;
  final List<Block> blocks;
  final HeaderFooter? header, footer, firstHeader, firstFooter;

  /// Starts on the same page as the previous section.
  final bool continuous;
}

/// A fully parsed Word file.
class DocxDocument {
  const DocxDocument(this.sections);

  final List<DocxSection> sections;
}
