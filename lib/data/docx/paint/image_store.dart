import 'dart:collection';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../model/blocks.dart';
import '../model/docx_document.dart';
import '../model/inlines.dart';

/// Decoded pictures of a document, looked up by the byte array they came from.
class ImageStore {
  final _images = HashMap<Uint8List, ui.Image>(equals: identical, hashCode: identityHashCode);

  /// Decodes every picture used by [doc]; pictures that cannot be decoded are skipped.
  Future<void> load(DocxDocument doc) async {
    final all = <Uint8List>{};
    void walk(List<Block> blocks) {
      for (final b in blocks) {
        switch (b) {
          case ParagraphBlock():
            for (final i in b.inlines) {
              if (i is ImageInline) all.add(i.bytes);
              if (i is FloatingImage) all.add(i.bytes);
              if (i is ShapeInline) walk(i.blocks);
            }
          case TableBlock():
            for (final r in b.rows) {
              for (final c in r.cells) {
                walk(c.blocks);
              }
            }
        }
      }
    }

    for (final s in doc.sections) {
      walk(s.blocks);
      for (final hf in [s.header, s.footer, s.firstHeader, s.firstFooter]) {
        if (hf != null) walk(hf.blocks);
      }
    }
    await loadBytes(all);
  }

  /// Decodes the given pictures (those already decoded are kept).
  Future<void> loadBytes(Iterable<Uint8List> all) async {
    for (final bytes in all) {
      if (_images.containsKey(bytes)) continue;
      try {
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        codec.dispose();
        _images[bytes] = frame.image;
      } on Object {
        // Unreadable picture: left out of the page.
      }
    }
  }

  ui.Image? lookup(Uint8List bytes) => _images[bytes];

  void dispose() {
    for (final i in _images.values) {
      i.dispose();
    }
    _images.clear();
  }
}
