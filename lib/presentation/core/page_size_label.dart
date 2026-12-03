import '../../domain/enums/page_size.dart';

/// Display texts of [PageSize].
extension PageSizeLabel on PageSize {
  String get shortLabel => switch (this) {
        PageSize.a4 => 'A4',
        PageSize.letter => 'Letter',
        PageSize.original => 'Original',
      };

  String get detailLabel => switch (this) {
        PageSize.a4 => '210 × 297 mm',
        PageSize.letter => '216 × 279 mm',
        PageSize.original => 'Same as the scan',
      };

  /// "A4 · 210 × 297 mm"
  String get fullLabel => '$shortLabel · $detailLabel';
}
