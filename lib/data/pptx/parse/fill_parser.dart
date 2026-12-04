import 'package:xml/xml.dart';

import '../../docx/parse/drawing_color.dart';
import '../../docx/parse/xml_helpers.dart';
import '../model/slide_model.dart';
import 'ppt_context.dart';

/// True when a shape-property element says something about its fill (also "no fill").
bool hasFillSpec(XmlElement? spPr) =>
    spPr != null &&
    spPr.childElements.any(
      (c) => const {
        'solidFill',
        'gradFill',
        'blipFill',
        'noFill',
        'pattFill',
        'grpFill',
      }.contains(c.name.local),
    );

/// Fill given directly in [spPr] (`p:spPr`, `a:tcPr`, `p:bgPr` ...); null for none / unsupported.
SlideFill? parseFill(XmlElement? spPr, PptxContext ctx) {
  if (spPr == null) return null;
  for (final c in spPr.childElements) {
    switch (c.name.local) {
      case 'solidFill':
        final color = solidColor(c, ctx.theme);
        return color == null ? null : SolidFill(color);
      case 'gradFill':
        return _gradient(c, ctx);
      case 'blipFill':
        final rid = c.child('blip')?.attr('embed');
        final rel = rid == null ? null : ctx.rels[rid];
        final bytes = rel == null ? null : ctx.package.bytes(rel.target);
        if (bytes == null) return null;
        return PictureFill(bytes, crop: _crop(c.child('srcRect')));
      case 'noFill':
        return null;
    }
  }
  return null;
}

List<double>? _crop(XmlElement? src) {
  if (src == null) return null;
  double f(String n) => (num.tryParse(src.attr(n) ?? '') ?? 0) / 100000.0;
  final c = [f('l'), f('t'), f('r'), f('b')];
  return c.any((v) => v != 0) ? c : null;
}

/// Same as [parseFill] but for a `blipFill` of a picture: the crop rectangle.
List<double>? parseCrop(XmlElement? blipFill) =>
    _crop(blipFill?.child('srcRect'));

SlideFill? _gradient(XmlElement g, PptxContext ctx) {
  final stops = <int>[];
  final pos = <double>[];
  for (final gs in g.child('gsLst')?.kids('gs') ?? const <XmlElement>[]) {
    final c = colorOfChild(gs, ctx);
    if (c == null) continue;
    stops.add(c);
    pos.add((num.tryParse(gs.attr('pos') ?? '') ?? 0) / 100000.0);
  }
  if (stops.length < 2) return stops.isEmpty ? null : SolidFill(stops.first);
  final lin = g.child('lin');
  final angle = (num.tryParse(lin?.attr('ang') ?? '') ?? 0) / 60000.0;
  return GradientFill(
    stops,
    pos,
    angle: angle,
    radial: g.child('path') != null,
  );
}

/// Colour of an element that holds a colour child directly (`a:gs`, `a:fillRef`, `a:fontRef`).
int? colorOfChild(XmlElement? e, PptxContext ctx) {
  final c = e?.childElements
      .where(
        (x) => const {
          'srgbClr',
          'schemeClr',
          'sysClr',
          'prstClr',
        }.contains(x.name.local),
      )
      .firstOrNull;
  if (c == null) return null;
  return solidColor(
    XmlElement(XmlName.parts('solidFill'), const [], [c.copy()]),
    ctx.theme,
  );
}

/// The outline from `a:ln` (null for none).
SlideStroke? parseStroke(XmlElement? ln, PptxContext ctx) {
  if (ln == null || ln.child('noFill') != null) return null;
  final color = solidColor(ln, ctx.theme);
  if (color == null) return null;
  final w = (num.tryParse(ln.attr('w') ?? '') ?? 12700) * emuToPt;
  return SlideStroke(
    color: color,
    width: w,
    dash: ln.child('prstDash')?.attr('val') ?? 'solid',
  );
}

/// Fill from the shape's style (`p:style/a:fillRef`) when the shape has none of its own.
SlideFill? styleFill(XmlElement? style, PptxContext ctx) {
  final ref = style?.child('fillRef');
  if (ref == null || ref.attr('idx') == '0' || ref.childElements.isEmpty)
    return null;
  final color = colorOfChild(ref, ctx);
  return color == null ? null : SolidFill(color);
}

/// Outline from the shape's style (`p:style/a:lnRef`).
SlideStroke? styleStroke(XmlElement? style, PptxContext ctx) {
  final ref = style?.child('lnRef');
  if (ref == null || ref.attr('idx') == '0' || ref.childElements.isEmpty)
    return null;
  final color = colorOfChild(ref, ctx);
  if (color == null) return null;
  return SlideStroke(color: color, width: ref.attr('idx') == '1' ? 0.75 : 1.0);
}

/// Shape outline: preset or free-form.
Geometry parseGeometry(XmlElement? spPr) {
  final prst = spPr?.child('prstGeom');
  if (prst != null) {
    final adj = <String, double>{};
    for (final gd in prst.child('avLst')?.kids('gd') ?? const <XmlElement>[]) {
      final name = gd.attr('name');
      final f = (gd.attr('fmla') ?? '').split(' ');
      final v = f.length > 1 ? num.tryParse(f[1]) : null;
      if (name != null && v != null) adj[name] = v.toDouble();
    }
    return Geometry(prst.attr('prst') ?? 'rect', adjust: adj);
  }
  final cust = spPr?.child('custGeom');
  if (cust != null) {
    final paths = <List<PathStep>>[];
    double pw = 1, ph = 1;
    for (final p
        in cust.child('pathLst')?.kids('path') ?? const <XmlElement>[]) {
      pw = (num.tryParse(p.attr('w') ?? '') ?? pw).toDouble();
      ph = (num.tryParse(p.attr('h') ?? '') ?? ph).toDouble();
      final steps = <PathStep>[];
      for (final s in p.childElements) {
        List<double> pts() => [
          for (final pt in s.kids('pt')) ...[
            (num.tryParse(pt.attr('x') ?? '') ?? 0).toDouble(),
            (num.tryParse(pt.attr('y') ?? '') ?? 0).toDouble(),
          ],
        ];
        switch (s.name.local) {
          case 'moveTo':
            steps.add(PathStep('M', pts()));
          case 'lnTo':
            steps.add(PathStep('L', pts()));
          case 'cubicBezTo':
            steps.add(PathStep('C', pts()));
          case 'quadBezTo':
            steps.add(PathStep('Q', pts()));
          case 'close':
            steps.add(const PathStep('Z', []));
        }
      }
      if (steps.isNotEmpty) paths.add(steps);
    }
    if (paths.isNotEmpty)
      return Geometry('custom', paths: paths, pathWidth: pw, pathHeight: ph);
  }
  return const Geometry('rect');
}
