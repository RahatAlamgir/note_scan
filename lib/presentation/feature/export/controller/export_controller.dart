import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_constants.dart';
import '../../../../domain/enums/export_format.dart';

/// Which pages to export.
enum ExportRange { all, current, custom }

/// UI state of the export options (placeholder, no files are written yet).
class ExportState {
  const ExportState({
    this.format = ExportFormat.pdf,
    this.quality = AppConstants.defaultExportQuality,
    this.range = ExportRange.all,
    this.pageCount = 3,
  });

  final ExportFormat format;
  final int quality;
  final ExportRange range;
  final int pageCount;

  /// Rough size estimate in MB, only for display.
  double get estimatedMb => quality / 100 * switch (format) {
        ExportFormat.pdf => 2.8,
        ExportFormat.png => 7.5,
        ExportFormat.jpg => 4.2,
      };

  ExportState copyWith({ExportFormat? format, int? quality, ExportRange? range}) =>
      ExportState(format: format ?? this.format, quality: quality ?? this.quality, range: range ?? this.range, pageCount: pageCount);
}

/// Controls the export options.
class ExportController extends Notifier<ExportState> {
  @override
  ExportState build() => const ExportState();

  void setFormat(ExportFormat f) => state = state.copyWith(format: f);

  void setQuality(int q) => state = state.copyWith(quality: q);

  void setRange(ExportRange r) => state = state.copyWith(range: r);
}

final exportControllerProvider = NotifierProvider.autoDispose<ExportController, ExportState>(ExportController.new);
