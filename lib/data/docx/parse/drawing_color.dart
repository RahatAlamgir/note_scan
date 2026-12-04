import 'dart:math' as math;

import 'package:xml/xml.dart';

import 'theme_parser.dart';
import 'xml_helpers.dart';

/// The colour inside a DrawingML fill element (`a:solidFill`), or null.
/// Handles srgbClr, schemeClr (with lumMod / lumOff / tint / shade) and prstClr.
int? solidColor(XmlElement? fill, DocxTheme theme) {
  final holder = fill?.name.local == 'solidFill' ? fill : fill?.child('solidFill');
  final c = holder?.childElements.firstOrNull;
  if (c == null) return null;
  int? base;
  switch (c.name.local) {
    case 'srgbClr':
      base = hexColor(c.attr('val'));
    case 'schemeClr':
      base = theme.colorOf(c.attr('val'));
    case 'sysClr':
      base = hexColor(c.attr('lastClr'));
    case 'prstClr':
      base = switch (c.attr('val')) { 'black' => 0xFF000000, 'white' => 0xFFFFFFFF, 'red' => 0xFFFF0000, 'green' => 0xFF008000, 'blue' => 0xFF0000FF, _ => null };
  }
  if (base == null) return null;
  var r = (base >> 16) & 0xFF, g = (base >> 8) & 0xFF, b = base & 0xFF;
  double? mod, off, tint, shade, alpha;
  for (final m in c.childElements) {
    final v = (num.tryParse(m.attr('val') ?? '') ?? 0) / 100000.0;
    switch (m.name.local) {
      case 'lumMod':
        mod = v;
      case 'lumOff':
        off = v;
      case 'tint':
        tint = v;
      case 'shade':
        shade = v;
      case 'alpha':
        alpha = v;
    }
  }
  if (mod != null || off != null) {
    final hsl = _toHsl(r, g, b);
    final l = (hsl[2] * (mod ?? 1) + (off ?? 0)).clamp(0.0, 1.0);
    final rgb = _fromHsl(hsl[0], hsl[1], l);
    r = rgb[0];
    g = rgb[1];
    b = rgb[2];
  }
  if (tint != null) {
    r = (255 - (255 - r) * tint).round();
    g = (255 - (255 - g) * tint).round();
    b = (255 - (255 - b) * tint).round();
  }
  if (shade != null) {
    r = (r * shade).round();
    g = (g * shade).round();
    b = (b * shade).round();
  }
  final a = ((alpha ?? 1.0).clamp(0.0, 1.0) * 255).round();
  return (a << 24) | (r.clamp(0, 255) << 16) | (g.clamp(0, 255) << 8) | b.clamp(0, 255);
}

List<double> _toHsl(int r8, int g8, int b8) {
  final r = r8 / 255, g = g8 / 255, b = b8 / 255;
  final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
  final l = (mx + mn) / 2;
  if (mx == mn) return [0, 0, l];
  final d = mx - mn;
  final s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
  double h;
  if (mx == r) {
    h = (g - b) / d + (g < b ? 6 : 0);
  } else if (mx == g) {
    h = (b - r) / d + 2;
  } else {
    h = (r - g) / d + 4;
  }
  return [h / 6, s, l];
}

List<int> _fromHsl(double h, double s, double l) {
  if (s == 0) {
    final v = (l * 255).round();
    return [v, v, v];
  }
  final q = l < 0.5 ? l * (1 + s) : l + s - l * s;
  final p = 2 * l - q;
  double f(double t) {
    var x = t;
    if (x < 0) x += 1;
    if (x > 1) x -= 1;
    if (x < 1 / 6) return p + (q - p) * 6 * x;
    if (x < 1 / 2) return q;
    if (x < 2 / 3) return p + (q - p) * (2 / 3 - x) * 6;
    return p;
  }

  return [(f(h + 1 / 3) * 255).round(), (f(h) * 255).round(), (f(h - 1 / 3) * 255).round()];
}
