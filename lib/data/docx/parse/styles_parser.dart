import 'package:xml/xml.dart';

import '../model/para_props.dart';
import '../model/run_props.dart';
import 'prop_parsers.dart';
import 'xml_helpers.dart';

/// One style from styles.xml (before resolving its parents).
class DocxStyle {
  DocxStyle({required this.id, required this.type, this.basedOn, required this.pPr, required this.rPr, required this.element, this.isDefault = false});

  final String id;

  /// "paragraph", "character", "table", "numbering".
  final String type;
  final String? basedOn;
  final ParaProps pPr;
  final RunProps rPr;
  final XmlElement element;
  final bool isDefault;
}

/// All styles plus the document defaults, with parent chains resolved.
class StyleSheet {
  StyleSheet._(this._styles, this.defaultPara, this.defaultRun, this.defaultParaStyle, this.defaultTableStyle, this._props);

  final Map<String, DocxStyle> _styles;
  final ParaProps defaultPara;
  final RunProps defaultRun;
  final String? defaultParaStyle, defaultTableStyle;
  final PropParsers _props;
  final _paraCache = <String, ParaProps>{};
  final _runCache = <String, RunProps>{};

  factory StyleSheet.parse(XmlDocument? doc, PropParsers props) {
    if (doc == null) return StyleSheet._({}, const ParaProps(), const RunProps(), null, null, props);
    final root = doc.rootElement;
    final defaults = root.child('docDefaults');
    final defRun = props.run(defaults?.child('rPrDefault')?.child('rPr'));
    final defPara = props.para(defaults?.child('pPrDefault')?.child('pPr'));
    final styles = <String, DocxStyle>{};
    String? defP, defT;
    for (final s in root.kids('style')) {
      final id = s.attr('styleId');
      if (id == null) continue;
      final type = s.attr('type') ?? 'paragraph';
      final isDef = s.attr('default') == '1' || s.attr('default') == 'true';
      if (isDef && type == 'paragraph') defP = id;
      if (isDef && type == 'table') defT = id;
      styles[id] = DocxStyle(
        id: id,
        type: type,
        basedOn: s.childAttr('basedOn'),
        pPr: props.para(s.child('pPr')),
        rPr: props.run(s.child('rPr')),
        element: s,
        isDefault: isDef,
      );
    }
    return StyleSheet._(styles, defPara, defRun, defP, defT, props);
  }

  DocxStyle? style(String? id) => id == null ? null : _styles[id];

  /// Paragraph properties of a paragraph style including all parents (not the defaults).
  ParaProps paraStyle(String? id) {
    if (id == null) return const ParaProps();
    return _paraCache.putIfAbsent(id, () {
      final chain = _chain(id);
      var p = const ParaProps();
      for (final s in chain) {
        p = p.merge(s.pPr);
      }
      return p;
    });
  }

  /// Character properties of a style (paragraph, character or table) with its parents.
  RunProps runStyle(String? id) {
    if (id == null) return const RunProps();
    return _runCache.putIfAbsent(id, () {
      var r = const RunProps();
      for (final s in _chain(id)) {
        r = r.merge(s.rPr);
      }
      return r;
    });
  }

  /// The style followed by its parents, base first.
  List<DocxStyle> chain(String? id) => id == null ? const [] : _chain(id);

  List<DocxStyle> _chain(String id) {
    final out = <DocxStyle>[];
    final seen = <String>{};
    String? cur = id;
    while (cur != null && seen.add(cur)) {
      final s = _styles[cur];
      if (s == null) break;
      out.insert(0, s);
      cur = s.basedOn;
    }
    return out;
  }

  /// Run properties for text in a paragraph: defaults, paragraph style, character style.
  RunProps effectiveRun({String? paraStyle, String? charStyle, RunProps? direct, RunProps? tableStyle}) {
    var r = defaultRun;
    r = r.merge(tableStyle);
    r = r.merge(runStyle(paraStyle ?? defaultParaStyle));
    r = r.merge(runStyle(charStyle));
    return r.merge(direct);
  }

  PropParsers get props => _props;
}
