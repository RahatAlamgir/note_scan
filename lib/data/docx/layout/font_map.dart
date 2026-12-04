/// A bundled font that stands in for a font used in a Word file.
class FontChoice {
  const FontChoice(this.family, this.lineRatio);

  /// Family name registered in pubspec.yaml (null = use the phone's own font).
  final String? family;

  /// Height of one line as a multiple of the font size (the font's natural
  /// line height, which equals Word's "single" spacing for the look-alike).
  final double lineRatio;
}

const _carlito = FontChoice('Carlito', 1.2207);
const _tinos = FontChoice('Tinos', 1.1499);
const _arimo = FontChoice('Arimo', 1.1499);
const _cousine = FontChoice('Cousine', 1.1328);

const _arimoNames = {
  'arial', 'arial narrow', 'arial unicode ms', 'helvetica', 'verdana', 'tahoma', 'trebuchet ms', 'segoe ui', 'liberation sans',
  'arimo', 'microsoft sans serif', 'lucida sans', 'lucida sans unicode', 'franklin gothic book', 'franklin gothic medium',
  'century gothic', 'segoe ui semibold', 'segoe ui light', 'impact', 'arial black', 'roboto', 'open sans', 'noto sans',
};
const _carlitoNames = {
  'calibri', 'calibri light', 'carlito', 'aptos', 'aptos display', 'aptos narrow', 'candara', 'corbel', 'gill sans mt', 'consolas light',
};
const _tinosNames = {
  'times new roman', 'times', 'cambria', 'cambria math', 'georgia', 'garamond', 'book antiqua', 'palatino linotype', 'palatino', 'century',
  'century schoolbook', 'constantia', 'liberation serif', 'tinos', 'baskerville old face', 'bookman old style', 'rockwell', 'perpetua',
};
const _cousineNames = {
  'courier new', 'courier', 'consolas', 'lucida console', 'monaco', 'liberation mono', 'cousine', 'menlo', 'source code pro',
};

/// Picks the bundled font for a Word font name. Names with non-Latin letters
/// (Chinese, Arabic ...) use the phone's own fonts.
FontChoice mapFont(String? name) {
  if (name == null || name.isEmpty) return _carlito;
  final n = name.toLowerCase().trim();
  if (n.codeUnits.any((c) => c > 0x024F)) return const FontChoice(null, 1.2);
  if (_arimoNames.contains(n)) return _arimo;
  if (_carlitoNames.contains(n)) return _carlito;
  if (_tinosNames.contains(n)) return _tinos;
  if (_cousineNames.contains(n)) return _cousine;
  if (n.contains('mono') || n.contains('courier') || n.contains('code')) return _cousine;
  if (n.contains('serif') && !n.contains('sans')) return _tinos;
  if (n.contains('sans') || n.contains('arial')) return _arimo;
  return _carlito;
}
