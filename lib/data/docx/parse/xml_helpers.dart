import 'package:xml/xml.dart';

/// Small helpers for reading WordprocessingML, ignoring namespace prefixes.
extension DocxXml on XmlElement {
  /// First child element with local name [name], or null.
  XmlElement? child(String name) {
    for (final c in childElements) {
      if (c.name.local == name) return c;
    }
    return null;
  }

  /// All child elements with local name [name].
  Iterable<XmlElement> kids(String name) => childElements.where((c) => c.name.local == name);

  /// Attribute with local name [name] (e.g. `val` for `w:val`), or null.
  String? attr(String name) {
    for (final a in attributes) {
      if (a.name.local == name) return a.value;
    }
    return null;
  }

  /// Attribute [name] of the child [childName] (`<w:b w:val="0"/>` -> "0").
  String? childAttr(String childName, [String name = 'val']) => child(childName)?.attr(name);

  /// First descendant with local name [name], or null.
  XmlElement? deep(String name) {
    for (final d in descendantElements) {
      if (d.name.local == name) return d;
    }
    return null;
  }

  /// A toggle property such as `<w:b/>` or `<w:b w:val="false"/>`: null when
  /// absent, otherwise whether it is on.
  bool? toggle(String childName) {
    final e = child(childName);
    if (e == null) return null;
    final v = e.attr('val');
    if (v == null) return true;
    return !(v == '0' || v == 'false' || v == 'off' || v == 'none');
  }
}

/// Twentieths of a point (twips) to points.
double? twips(String? v) {
  final n = num.tryParse(v ?? '');
  return n == null ? null : n / 20.0;
}

/// Eighths of a point (border sizes) to points.
double? eighths(String? v) {
  final n = num.tryParse(v ?? '');
  return n == null ? null : n / 8.0;
}

/// "RRGGBB" to an opaque ARGB int; "auto" and bad input give null.
int? hexColor(String? v) {
  if (v == null || v.length != 6) return null;
  final n = int.tryParse(v, radix: 16);
  return n == null ? null : 0xFF000000 | n;
}
