import '../enums/export_format.dart';
import '../enums/page_size.dart';

/// Which pages to export. Numbers start at 1 and include both ends.
class PageRange {
  const PageRange(this.from, this.to);

  /// Just one page.
  const PageRange.single(int page) : this(page, page);

  final int from;
  final int to;

  bool contains(int pageNumber) => pageNumber >= from && pageNumber <= to;
}

/// Choices made on the export sheet.
class ExportOptions {
  const ExportOptions({
    this.format = ExportFormat.pdf,
    this.quality = 85,
    this.pageSize = PageSize.a4,
    this.pageRange,
  });

  final ExportFormat format;

  /// JPEG/PDF image quality, 1-100.
  final int quality;
  final PageSize pageSize;

  /// Null means all pages.
  final PageRange? pageRange;

  ExportOptions copyWith({ExportFormat? format, int? quality, PageSize? pageSize, PageRange? pageRange, bool allPages = false}) {
    return ExportOptions(
      format: format ?? this.format,
      quality: quality ?? this.quality,
      pageSize: pageSize ?? this.pageSize,
      pageRange: allPages ? null : (pageRange ?? this.pageRange),
    );
  }
}
