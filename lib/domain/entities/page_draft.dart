import '../enums/page_filter.dart';
import 'crop_quad.dart';

/// A page that is not saved yet: a source image plus the edits chosen for it.
/// Turned into a `ScanPage` when the document is saved.
class PageDraft {
  const PageDraft({
    required this.sourcePath,
    this.filter = PageFilter.original,
    this.filterAmount = defaultFilterAmount,
    this.rotation = 0,
    this.crop = CropQuad.full,
  });

  /// Image file from the scanner, gallery or file picker.
  final String sourcePath;
  final PageFilter filter;

  /// Filter strength in percent.
  final int filterAmount;
  final int rotation;
  final CropQuad crop;
}
