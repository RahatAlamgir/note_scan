import 'package:xml/xml.dart';

import '../../docx/parse/docx_package.dart';
import '../../docx/parse/theme_parser.dart';
import '../../docx/parse/xml_helpers.dart';

/// Points per EMU (English Metric Unit).
const double emuToPt = 1 / 12700;

double emuOf(String? v, [double fallback = 0]) =>
    (num.tryParse(v ?? '') ?? (fallback / emuToPt)) * emuToPt;

/// What the slide parsers share: the package, the colours / fonts and the
/// relationships of the part being read (slide, layout or master).
class PptxContext {
  PptxContext({required this.package, required this.theme});

  final DocxPackage package;
  DocxTheme theme;

  /// Relationships of the current part.
  Map<String, DocxRel> rels = const {};

  /// Table styles of ppt/tableStyles.xml by style id.
  Map<String, XmlElement> tableStyles = const {};

  /// Number shown by "slide number" fields.
  int slideNumber = 1;

  /// Theme with the master's colour map applied (bg1 -> lt1, tx1 -> dk1 ...).
  static DocxTheme withColorMap(DocxTheme base, XmlElement? clrMap) {
    if (clrMap == null) return base;
    final colors = {...base.colors};
    for (final a in clrMap.attributes) {
      final mapped = base.colors[a.value];
      if (mapped != null) colors[a.name.local] = mapped;
    }
    return DocxTheme(
      majorFont: base.majorFont,
      minorFont: base.minorFont,
      colors: colors,
    );
  }

  /// Reads `a:xfrm` / `p:xfrm`: (x, y, w, h, rotation degrees, flipH, flipV) in points, or null.
  ({
    double x,
    double y,
    double w,
    double h,
    double rot,
    bool flipH,
    bool flipV,
    double chX,
    double chY,
    double chW,
    double chH,
  })?
  xfrm(XmlElement? e) {
    if (e == null) return null;
    final off = e.child('off'), ext = e.child('ext');
    if (off == null || ext == null) return null;
    final chOff = e.child('chOff'), chExt = e.child('chExt');
    return (
      x: emuOf(off.attr('x')),
      y: emuOf(off.attr('y')),
      w: emuOf(ext.attr('cx')),
      h: emuOf(ext.attr('cy')),
      rot: (num.tryParse(e.attr('rot') ?? '') ?? 0) / 60000.0,
      flipH: e.attr('flipH') == '1' || e.attr('flipH') == 'true',
      flipV: e.attr('flipV') == '1' || e.attr('flipV') == 'true',
      chX: emuOf(chOff?.attr('x')),
      chY: emuOf(chOff?.attr('y')),
      chW: emuOf(chExt?.attr('cx')),
      chH: emuOf(chExt?.attr('cy')),
    );
  }
}
