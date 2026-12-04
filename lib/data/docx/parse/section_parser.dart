import 'package:xml/xml.dart';

import '../model/docx_document.dart';
import 'body_parser.dart';
import 'docx_package.dart';
import 'parse_context.dart';
import 'xml_helpers.dart';

/// Page setup and header / footer links read from a `w:sectPr`.
class SectionInfo {
  const SectionInfo({required this.setup, required this.continuous, this.headerIds = const {}, this.footerIds = const {}});

  final PageSetup setup;
  final bool continuous;

  /// "default" / "first" / "even" to relationship id.
  final Map<String, String> headerIds, footerIds;
}

SectionInfo parseSectPr(XmlElement? s) {
  if (s == null) return const SectionInfo(setup: PageSetup(), continuous: false);
  final sz = s.child('pgSz');
  final mar = s.child('pgMar');
  const base = PageSetup();
  var w = twips(sz?.attr('w')) ?? base.width;
  var h = twips(sz?.attr('h')) ?? base.height;
  if (sz?.attr('orient') == 'landscape' && w < h) {
    final t = w;
    w = h;
    h = t;
  }
  double m(String n, double d) => (twips(mar?.attr(n)) ?? d).abs();
  final headers = <String, String>{}, footers = <String, String>{};
  for (final r in s.kids('headerReference')) {
    final id = r.attr('id');
    if (id != null) headers[r.attr('type') ?? 'default'] = id;
  }
  for (final r in s.kids('footerReference')) {
    final id = r.attr('id');
    if (id != null) footers[r.attr('type') ?? 'default'] = id;
  }
  return SectionInfo(
    setup: PageSetup(
      width: w,
      height: h,
      top: m('top', base.top),
      bottom: m('bottom', base.bottom),
      left: m('left', base.left),
      right: m('right', base.right),
      header: m('header', base.header),
      footer: m('footer', base.footer),
      titlePage: s.child('titlePg') != null,
    ),
    continuous: s.childAttr('type') == 'continuous',
    headerIds: headers,
    footerIds: footers,
  );
}

/// Reads a header or footer part into blocks.
HeaderFooter? readHeaderFooter(String? relId, ParseContext ctx, Map<String, DocxRel> docRels, BodyParser Function() newBody) {
  if (relId == null) return null;
  final rel = docRels[relId];
  if (rel == null) return null;
  final doc = ctx.package.xml(rel.target);
  if (doc == null) return null;
  final saved = ctx.rels;
  ctx.rels = ctx.package.rels(rel.target);
  try {
    return HeaderFooter(newBody().blocks(doc.rootElement));
  } finally {
    ctx.rels = saved;
  }
}
