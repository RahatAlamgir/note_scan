import 'dart:typed_data';

import 'package:xml/xml.dart';

import '../docx/parse/docx_package.dart';
import '../docx/parse/theme_parser.dart';
import '../docx/parse/xml_helpers.dart';
import 'model/slide_model.dart';
import 'parse/fill_parser.dart';
import 'parse/placeholder.dart';
import 'parse/ppt_context.dart';
import 'parse/shape_parser.dart';
import 'parse/text_levels.dart';

/// Reads a .pptx file into a [Presentation] (slides with their shapes, from
/// slide, layout and master put together).
class PptxReader {
  const PptxReader();

  /// Throws a [FormatException] when [bytes] is not a PowerPoint file.
  Presentation read(Uint8List bytes) {
    final pkg = DocxPackage.open(bytes, requiredPart: 'ppt/presentation.xml');
    final pres = pkg.xml('ppt/presentation.xml')!.rootElement;
    final presRels = pkg.rels('ppt/presentation.xml');
    final size = pres.child('sldSz');
    final width = emuOf(size?.attr('cx'), 720),
        height = emuOf(size?.attr('cy'), 405);
    final first = int.tryParse(pres.attr('firstSlideNum') ?? '') ?? 1;

    final tableStyles = <String, XmlElement>{};
    final tsDoc = pkg.xml('ppt/tableStyles.xml');
    for (final s
        in tsDoc?.rootElement.kids('tblStyle') ?? const <XmlElement>[]) {
      final id = s.attr('styleId');
      if (id != null) tableStyles[id] = s;
    }

    final masters = <String, _Master>{};
    final layouts = <String, _Layout>{};
    final slides = <SlideModel>[];
    final ids =
        pres.child('sldIdLst')?.kids('sldId').toList() ?? const <XmlElement>[];
    for (var i = 0; i < ids.length; i++) {
      final rid = _relId(ids[i]);
      final path = rid == null ? null : presRels[rid]?.target;
      if (path == null) continue;
      final slide = _slide(
        pkg,
        path,
        first + i,
        pres,
        tableStyles,
        masters,
        layouts,
      );
      if (slide != null) slides.add(slide);
    }
    if (slides.isEmpty) throw const FormatException('No slides');
    return Presentation(width: width, height: height, slides: slides);
  }

  /// `r:id` whatever prefix the file uses for the relationships namespace.
  String? _relId(XmlElement e) {
    for (final a in e.attributes) {
      if (a.name.local == 'id' && a.name.prefix != null) return a.value;
    }
    return null;
  }

  SlideModel? _slide(
    DocxPackage pkg,
    String path,
    int number,
    XmlElement pres,
    Map<String, XmlElement> tableStyles,
    Map<String, _Master> masters,
    Map<String, _Layout> layouts,
  ) {
    final doc = pkg.xml(path);
    if (doc == null) return null;
    final root = doc.rootElement;
    if (root.attr('show') == '0') return null;
    final rels = pkg.rels(path);
    final layoutPath = rels.values
        .where((r) => r.type.endsWith('/slideLayout'))
        .firstOrNull
        ?.target;
    final layout = layoutPath == null
        ? null
        : layouts.putIfAbsent(
            layoutPath,
            () => _loadLayout(pkg, layoutPath, pres, tableStyles, masters),
          );
    final master =
        layout?.master ??
        (masters.values.firstOrNull ??
            _loadMaster(
              pkg,
              _firstMasterPath(pkg),
              pres,
              tableStyles,
              masters,
            ));

    final ctx = PptxContext(package: pkg, theme: master.theme)
      ..rels = rels
      ..tableStyles = tableStyles
      ..slideNumber = number;
    final cSld = root.child('cSld');
    final tree = cSld?.child('spTree');
    final own = tree == null
        ? const <SlideNode>[]
        : ShapeParser(
            ctx,
            layoutTree: layout?.tree,
            masterTree: master.tree,
            styles: master.styles,
          ).parse(tree, placeholders: true);

    final hideAll = root.attr('showMasterSp') == '0';
    final nodes = <SlideNode>[
      if (!hideAll && (layout?.showMaster ?? true)) ...master.nodes,
      if (!hideAll && layout != null) ...layout.nodes,
      ...own,
    ];
    final bg =
        _background(cSld?.child('bg'), ctx) ??
        layout?.background ??
        master.background;
    return SlideModel(number: number, background: bg, nodes: nodes);
  }

  String _firstMasterPath(DocxPackage pkg) {
    for (var i = 1; i < 50; i++) {
      final p = 'ppt/slideMasters/slideMaster$i.xml';
      if (pkg.has(p)) return p;
    }
    throw const FormatException('No slide master');
  }

  SlideFill? _background(XmlElement? bg, PptxContext ctx) {
    if (bg == null) return null;
    final pr = bg.child('bgPr');
    if (pr != null) return parseFill(pr, ctx);
    final ref = bg.child('bgRef');
    final c = colorOfChild(ref, ctx);
    return c == null ? null : SolidFill(c);
  }

  _Master _loadMaster(
    DocxPackage pkg,
    String path,
    XmlElement pres,
    Map<String, XmlElement> tableStyles,
    Map<String, _Master> cache,
  ) {
    final cached = cache[path];
    if (cached != null) return cached;
    final root = pkg.xml(path)!.rootElement;
    final rels = pkg.rels(path);
    final themePath = rels.values
        .where((r) => r.type.endsWith('/theme'))
        .firstOrNull
        ?.target;
    final theme = PptxContext.withColorMap(
      DocxTheme.parse(themePath == null ? null : pkg.xml(themePath)),
      root.child('clrMap'),
    );
    final ctx = PptxContext(package: pkg, theme: theme)
      ..rels = rels
      ..tableStyles = tableStyles;
    final tx = root.child('txStyles');
    final styles = TextStyles(
      title: ListStyle.parse(tx?.child('titleStyle'), ctx),
      body: ListStyle.parse(tx?.child('bodyStyle'), ctx),
      other: ListStyle.parse(tx?.child('otherStyle'), ctx),
      defaults: ListStyle.parse(pres.child('defaultTextStyle'), ctx),
    );
    final cSld = root.child('cSld');
    final tree = cSld?.child('spTree');
    final master = _Master(
      theme: theme,
      tree: tree,
      styles: styles,
      background: _background(cSld?.child('bg'), ctx),
      nodes: tree == null
          ? const []
          : ShapeParser(ctx, styles: styles).parse(tree, placeholders: false),
    );
    cache[path] = master;
    return master;
  }

  _Layout _loadLayout(
    DocxPackage pkg,
    String path,
    XmlElement pres,
    Map<String, XmlElement> tableStyles,
    Map<String, _Master> masters,
  ) {
    final root = pkg.xml(path)!.rootElement;
    final rels = pkg.rels(path);
    final masterPath =
        rels.values
            .where((r) => r.type.endsWith('/slideMaster'))
            .firstOrNull
            ?.target ??
        _firstMasterPath(pkg);
    final master = _loadMaster(pkg, masterPath, pres, tableStyles, masters);
    final ctx = PptxContext(package: pkg, theme: master.theme)
      ..rels = rels
      ..tableStyles = tableStyles;
    final cSld = root.child('cSld');
    final tree = cSld?.child('spTree');
    return _Layout(
      master: master,
      tree: tree,
      showMaster: root.attr('showMasterSp') != '0',
      background: _background(cSld?.child('bg'), ctx),
      nodes: tree == null
          ? const []
          : ShapeParser(
              ctx,
              masterTree: master.tree,
              styles: master.styles,
            ).parse(tree, placeholders: false),
    );
  }
}

class _Master {
  _Master({
    required this.theme,
    required this.tree,
    required this.styles,
    required this.background,
    required this.nodes,
  });

  final DocxTheme theme;
  final XmlElement? tree;
  final TextStyles styles;
  final SlideFill? background;
  final List<SlideNode> nodes;
}

class _Layout {
  _Layout({
    required this.master,
    required this.tree,
    required this.showMaster,
    required this.background,
    required this.nodes,
  });

  final _Master master;
  final XmlElement? tree;
  final bool showMaster;
  final SlideFill? background;
  final List<SlideNode> nodes;
}
