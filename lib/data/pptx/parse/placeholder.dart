import 'package:xml/xml.dart';

import '../../docx/parse/xml_helpers.dart';
import 'ppt_context.dart';
import 'text_levels.dart';

/// A shape's `p:ph` marker: which slot of the layout it fills.
class PhRef {
  const PhRef(this.type, this.idx);

  final String? type;
  final int? idx;

  /// Types that fill the same kind of slot ("ctrTitle" is a title ...).
  String get group => switch (type) {
    'title' || 'ctrTitle' => 'title',
    'dt' => 'dt',
    'ftr' => 'ftr',
    'sldNum' => 'sldNum',
    _ => 'body',
  };

  /// Which master text style applies.
  String get styleKind => switch (group) {
    'title' => 'title',
    'dt' || 'ftr' || 'sldNum' => 'other',
    _ => 'body',
  };
}

/// The `p:ph` of a shape / picture / frame, or null for an ordinary shape.
PhRef? placeholderOf(XmlElement shape) {
  final nv = shape.childElements
      .where((c) => c.name.local.startsWith('nv'))
      .firstOrNull;
  final ph = nv?.child('nvPr')?.child('ph');
  if (ph == null) return null;
  return PhRef(ph.attr('type'), int.tryParse(ph.attr('idx') ?? ''));
}

const _shapeNames = {'sp', 'pic', 'graphicFrame', 'cxnSp'};

/// The shape in [tree] (an `spTree`) that [ref] inherits from: same idx, else same slot type.
XmlElement? findPlaceholder(XmlElement? tree, PhRef ref) {
  if (tree == null) return null;
  XmlElement? byType;
  for (final s in tree.childElements) {
    if (!_shapeNames.contains(s.name.local)) continue;
    final p = placeholderOf(s);
    if (p == null) continue;
    if (ref.idx != null && p.idx == ref.idx && p.group == ref.group) return s;
    if (ref.idx != null && p.idx == ref.idx && byType == null) byType = s;
    if (p.group == ref.group && p.idx == null && byType == null) byType = s;
  }
  if (byType != null) return byType;
  // Same slot type with any idx (first one).
  for (final s in tree.childElements) {
    if (!_shapeNames.contains(s.name.local)) continue;
    final p = placeholderOf(s);
    if (p != null && p.group == ref.group) return s;
  }
  return null;
}

/// Text box settings from `a:bodyPr`, layered master -> layout -> slide.
class BodyProps {
  const BodyProps({
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.anchor,
    this.wrap,
    this.fontScale,
    this.lineReduction,
  });

  final double? left, top, right, bottom;
  final String? anchor;
  final bool? wrap;
  final double? fontScale, lineReduction;

  factory BodyProps.parse(XmlElement? e) {
    if (e == null) return const BodyProps();
    double? emu(String n) {
      final v = num.tryParse(e.attr(n) ?? '');
      return v == null ? null : v * emuToPt;
    }

    final fit = e.child('normAutofit');
    final scale = num.tryParse(fit?.attr('fontScale') ?? '');
    final red = num.tryParse(fit?.attr('lnSpcReduction') ?? '');
    return BodyProps(
      left: emu('lIns'),
      top: emu('tIns'),
      right: emu('rIns'),
      bottom: emu('bIns'),
      anchor: switch (e.attr('anchor')) {
        'ctr' => 'ctr',
        'b' => 'b',
        't' => 't',
        _ => null,
      },
      wrap: e.attr('wrap') == null ? null : e.attr('wrap') != 'none',
      fontScale: fit == null ? null : (scale == null ? 1.0 : scale / 100000.0),
      lineReduction: fit == null ? null : (red == null ? 0.0 : red / 100000.0),
    );
  }

  BodyProps over(BodyProps o) => BodyProps(
    left: o.left ?? left,
    top: o.top ?? top,
    right: o.right ?? right,
    bottom: o.bottom ?? bottom,
    anchor: o.anchor ?? anchor,
    wrap: o.wrap ?? wrap,
    fontScale: o.fontScale ?? fontScale,
    lineReduction: o.lineReduction ?? lineReduction,
  );
}

/// Text styles of the master (`p:txStyles`) plus the presentation default.
class TextStyles {
  const TextStyles({
    required this.title,
    required this.body,
    required this.other,
    required this.defaults,
  });

  final ListStyle title, body, other, defaults;

  ListStyle forKind(String kind) => switch (kind) {
    'title' => title,
    'body' => body,
    _ => other,
  };
}
