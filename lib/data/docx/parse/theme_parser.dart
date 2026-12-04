import 'package:xml/xml.dart';

import 'xml_helpers.dart';

/// Fonts and colours of the document theme.
class DocxTheme {
  const DocxTheme({this.majorFont = 'Calibri Light', this.minorFont = 'Calibri', this.colors = const {}});

  final String majorFont, minorFont;

  /// "accent1", "dk1", "lt1" ... to ARGB.
  final Map<String, int> colors;

  factory DocxTheme.parse(XmlDocument? doc) {
    if (doc == null) return const DocxTheme();
    var major = 'Calibri Light', minor = 'Calibri';
    final colors = <String, int>{};
    final scheme = doc.rootElement.deep('fontScheme');
    major = scheme?.child('majorFont')?.childAttr('latin', 'typeface') ?? major;
    minor = scheme?.child('minorFont')?.childAttr('latin', 'typeface') ?? minor;
    final clr = doc.rootElement.deep('clrScheme');
    for (final c in clr?.childElements ?? const <XmlElement>[]) {
      final e = c.childElements.firstOrNull;
      final v = e?.attr('val') ?? e?.attr('lastClr');
      final color = hexColor(v);
      if (color != null) colors[c.name.local] = color;
    }
    return DocxTheme(majorFont: major, minorFont: minor, colors: colors);
  }

  /// Colour of a theme name used in documents ("text1", "accent2" ...).
  int? colorOf(String? name) {
    final direct = colors[name];
    if (direct != null) return direct;
    final key = switch (name) {
      'text1' || 'tx1' => 'dk1',
      'background1' || 'bg1' => 'lt1',
      'text2' || 'tx2' => 'dk2',
      'background2' || 'bg2' => 'lt2',
      _ => name,
    };
    return colors[key];
  }

  /// Resolves "majorHAnsi" / "minorHAnsi" style names to a real font name.
  String? fontOf(String? name) {
    if (name == null) return null;
    if (name.startsWith('major')) return majorFont;
    if (name.startsWith('minor')) return minorFont;
    return name;
  }
}
