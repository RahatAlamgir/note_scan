import '../enums/page_filter.dart';
import 'crop_quad.dart';

/// One scanned page. The original image is never changed; [filter],
/// [rotation] and [crop] are edit parameters used to build [processedPath].
class ScanPage {
  const ScanPage({
    required this.id,
    required this.documentId,
    required this.index,
    required this.originalPath,
    required this.processedPath,
    required this.thumbnailPath,
    this.filter = PageFilter.original,
    this.filterAmount = defaultFilterAmount,
    this.rotation = 0,
    this.crop = CropQuad.full,
  });

  final String id;
  final String documentId;

  /// Position inside the document, starting at 0.
  final int index;
  final String originalPath;
  final String processedPath;
  final String thumbnailPath;
  final PageFilter filter;

  /// Filter strength in percent (0..100).
  final int filterAmount;

  /// Clockwise rotation in degrees: 0, 90, 180 or 270.
  final int rotation;
  final CropQuad crop;

  ScanPage copyWith({
    int? index,
    String? processedPath,
    String? thumbnailPath,
    PageFilter? filter,
    int? filterAmount,
    int? rotation,
    CropQuad? crop,
  }) {
    return ScanPage(
      id: id,
      documentId: documentId,
      index: index ?? this.index,
      originalPath: originalPath,
      processedPath: processedPath ?? this.processedPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      filter: filter ?? this.filter,
      filterAmount: filterAmount ?? this.filterAmount,
      rotation: rotation ?? this.rotation,
      crop: crop ?? this.crop,
    );
  }
}
