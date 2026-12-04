import 'dart:io';

import 'package:flutter/services.dart';

/// `flutter test` draws every font as blocks unless the fonts are loaded by
/// hand. Registers the four look-alike families used for Word files.
Future<void> loadDocxFonts() async {
  const families = {'Carlito': 'carlito', 'Tinos': 'tinos', 'Arimo': 'arimo', 'Cousine': 'cousine'};
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    for (final style in ['Regular', 'Bold', 'Italic', 'BoldItalic']) {
      final bytes = File('assets/fonts/${e.value}/${e.key}-$style.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}
