import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;

import '../model/docx_document.dart';
import 'laid_block.dart';

/// Something that is not part of the text flow (a picture or a shape) placed on the page.
class FloatDraw {
  const FloatDraw(this.behind, this.paint);

  /// Drawn before the text (true) or after it.
  final bool behind;

  /// Draws it; the callback finds decoded pictures.
  final void Function(Canvas canvas, ui.Image? Function(Uint8List bytes) images) paint;
}

/// One page of the result: what is on it and where the header / footer come from.
class PageLayout {
  PageLayout(this.setup, this.section, this.indexInSection);

  final PageSetup setup;
  final DocxSection section;

  /// 0 for the first page of its section (selects the "first page" header).
  final int indexInSection;

  /// Drawing commands in order; each draws one piece of the body.
  final List<void Function(Canvas canvas)> items = [];
  final List<FloatDraw> floats = [];

  HeaderFooter? get header => indexInSection == 0 && setup.titlePage ? section.firstHeader : section.header;
  HeaderFooter? get footer => indexInSection == 0 && setup.titlePage ? section.firstFooter : section.footer;
}

/// All pages plus the objects to dispose when drawing is done.
class PagedDocument {
  PagedDocument(this.pages, this._owned);

  final List<PageLayout> pages;
  final List<Laid> _owned;

  void dispose() {
    for (final l in _owned) {
      l.dispose();
    }
  }
}
