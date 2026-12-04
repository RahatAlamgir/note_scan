import 'package:xml/xml.dart';

import '../model/inlines.dart';
import 'drawing_color.dart';
import 'parse_context.dart';
import 'xml_helpers.dart';

const double _emuPerPt = 12700;

/// Reads a `w:drawing` / `w:pict` into an image inline, or null when the
/// picture cannot be used (shapes, charts, unsupported formats).
Inline? parseDrawing(XmlElement drawing, ParseContext ctx) {
  final anchor = drawing.child('anchor');
  final inline = drawing.child('inline');
  final holder = anchor ?? inline;
  if (holder == null) return null;
  final ext = holder.child('extent');
  final cx = num.tryParse(ext?.attr('cx') ?? '');
  final cy = num.tryParse(ext?.attr('cy') ?? '');
  final wsp = holder.deep('wsp');
  if (wsp != null && cx != null && cy != null) return _shape(holder, wsp, cx / _emuPerPt, cy / _emuPerPt, ctx);
  final blip = holder.deep('blip');
  final rid = blip?.attr('embed');
  if (cx == null || cy == null || rid == null) return null;
  final rel = ctx.rels[rid];
  if (rel == null) return null;
  final bytes = ctx.package.bytes(rel.target);
  if (bytes == null || !_isPicture(bytes)) return null;
  final w = cx / _emuPerPt, h = cy / _emuPerPt;
  final src = holder.deep('srcRect');
  List<double>? crop;
  if (src != null) {
    double f(String n) => (num.tryParse(src.attr(n) ?? '') ?? 0) / 100000.0;
    final c = [f('l'), f('t'), f('r'), f('b')];
    if (c.any((v) => v != 0)) crop = c;
  }
  if (anchor == null) return ImageInline(bytes: bytes, width: w, height: h, crop: crop);
  final wrapNone = anchor.child('wrapNone') != null;
  final behind = anchor.attr('behindDoc') == '1' || anchor.attr('behindDoc') == 'true';
  if (!wrapNone && !behind) return ImageInline(bytes: bytes, width: w, height: h, crop: crop);
  final ph = anchor.child('positionH');
  final pv = anchor.child('positionV');
  return FloatingImage(
    bytes: bytes,
    width: w,
    height: h,
    hRelative: ph?.attr('relativeFrom') ?? 'column',
    hOffset: (num.tryParse(ph?.child('posOffset')?.innerText ?? '') ?? 0) / _emuPerPt,
    hAlign: ph?.child('align')?.innerText,
    vRelative: pv?.attr('relativeFrom') ?? 'paragraph',
    vOffset: (num.tryParse(pv?.child('posOffset')?.innerText ?? '') ?? 0) / _emuPerPt,
    vAlign: pv?.child('align')?.innerText,
    behind: behind,
    crop: crop,
  );
}

/// PNG, JPEG, GIF or WebP magic numbers (EMF / WMF / SVG are not drawn).
bool _isPicture(List<int> b) {
  if (b.length < 12) return false;
  if (b[0] == 0x89 && b[1] == 0x50) return true;
  if (b[0] == 0xFF && b[1] == 0xD8) return true;
  if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) return true;
  if (b[0] == 0x52 && b[1] == 0x49 && b[8] == 0x57) return true;
  return false;
}

/// A `wps:wsp` shape (box, rounded box, ellipse, line) with optional text.
Inline? _shape(XmlElement holder, XmlElement wsp, double w, double h, ParseContext ctx) {
  final spPr = wsp.child('spPr');
  final prst = spPr?.child('prstGeom')?.attr('prst') ?? 'rect';
  final geometry = switch (prst) {
    'roundRect' => 'roundRect',
    'ellipse' => 'ellipse',
    'line' || 'straightConnector1' => 'line',
    _ => 'rect',
  };
  final style = wsp.child('style');
  int? fill = solidColor(spPr, ctx.theme);
  if (fill == null && spPr?.child('noFill') == null && spPr?.child('gradFill') == null) {
    final ref = style?.child('fillRef');
    if (ref != null && ref.attr('idx') != '0' && ref.childElements.isNotEmpty) fill = solidColor(_wrap(ref.childElements.first), ctx.theme);
  }
  final ln = spPr?.child('ln');
  int? lineColor;
  var lineWidth = 0.0;
  if (ln != null && ln.child('noFill') == null) {
    lineColor = solidColor(ln, ctx.theme);
    lineWidth = (num.tryParse(ln.attr('w') ?? '') ?? 9525) / _emuPerPt;
  } else if (ln == null) {
    final ref = style?.child('lnRef');
    if (ref != null && ref.attr('idx') != '0' && ref.childElements.isNotEmpty) {
      lineColor = solidColor(_wrap(ref.childElements.first), ctx.theme);
      lineWidth = 0.75;
    }
  }
  final content = wsp.child('txbx')?.child('txbxContent');
  final body = wsp.child('bodyPr');
  double inset(String n, double d) => (num.tryParse(body?.attr(n) ?? '') ?? d * _emuPerPt) / _emuPerPt;
  final anchor = holder.name.local == 'anchor' ? holder : null;
  final ph = anchor?.child('positionH');
  final pv = anchor?.child('positionV');
  return ShapeInline(
    width: w,
    height: h,
    geometry: geometry,
    fill: fill,
    lineColor: lineColor,
    lineWidth: lineWidth,
    blocks: content == null ? const [] : ctx.parseBlocks(content),
    insets: [inset('lIns', 7.2), inset('tIns', 3.6), inset('rIns', 7.2), inset('bIns', 3.6)],
    textAnchor: body?.attr('anchor') ?? 't',
    hRelative: ph?.attr('relativeFrom') ?? 'column',
    hOffset: (num.tryParse(ph?.child('posOffset')?.innerText ?? '') ?? 0) / _emuPerPt,
    hAlign: ph?.child('align')?.innerText,
    vRelative: pv?.attr('relativeFrom') ?? 'paragraph',
    vOffset: (num.tryParse(pv?.child('posOffset')?.innerText ?? '') ?? 0) / _emuPerPt,
    vAlign: pv?.child('align')?.innerText,
    behind: anchor?.attr('behindDoc') == '1' || anchor?.attr('behindDoc') == 'true',
  );
}

/// Wraps a colour element so [solidColor] can read it.
XmlElement _wrap(XmlElement color) => XmlElement(XmlName.qualified('solidFill'), const [], [color.copy()]);
