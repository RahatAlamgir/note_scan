import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/utils/result.dart';
import '../../../../domain/entities/document.dart';
import '../../../../domain/entities/export_options.dart';
import '../../../../domain/enums/export_format.dart';
import '../../../../domain/enums/page_size.dart';
import '../../document/controller/document_controller.dart';
import '../../settings/controller/settings_controller.dart';

/// Which pages to export.
enum ExportRange { all, current, custom }

/// UI state of the export options.
class ExportState {
  const ExportState({
    this.format = ExportFormat.pdf,
    this.quality = 85,
    this.pageSize = PageSize.a4,
    this.range = ExportRange.all,
    this.custom = const PageRange(1, 1),
    this.pageCount = 1,
    this.sourceBytes = 0,
    this.working = false,
  });

  final ExportFormat format;
  final int quality;
  final PageSize pageSize;
  final ExportRange range;

  /// Pages used when [range] is [ExportRange.custom] (1-based).
  final PageRange custom;
  final int pageCount;

  /// Size of the page images of the whole document (for the estimate).
  final int sourceBytes;
  final bool working;

  /// Pages that will be exported, given the range.
  int pagesIn(int? currentPage) => switch (range) {
        ExportRange.all => pageCount,
        ExportRange.current => 1,
        ExportRange.custom => (custom.to.clamp(1, pageCount) - custom.from.clamp(1, pageCount) + 1).clamp(1, pageCount),
      };

  /// Rough size estimate in MB, only for display.
  double estimatedMb(int? currentPage) {
    final share = pageCount == 0 ? 0 : pagesIn(currentPage) / pageCount;
    final base = sourceBytes * share / (1024 * 1024);
    return switch (format) {
      ExportFormat.pdf => base * quality / 90,
      ExportFormat.jpg => base * quality / 90,
      ExportFormat.png => base * 2.5,
    };
  }

  ExportState copyWith({
    ExportFormat? format,
    int? quality,
    PageSize? pageSize,
    ExportRange? range,
    PageRange? custom,
    int? pageCount,
    int? sourceBytes,
    bool? working,
  }) =>
      ExportState(
        format: format ?? this.format,
        quality: quality ?? this.quality,
        pageSize: pageSize ?? this.pageSize,
        range: range ?? this.range,
        custom: custom ?? this.custom,
        pageCount: pageCount ?? this.pageCount,
        sourceBytes: sourceBytes ?? this.sourceBytes,
        working: working ?? this.working,
      );
}

/// Controls the export options of one document and runs save / share.
class ExportController extends Notifier<ExportState> {
  ExportController(this.documentId);

  final String documentId;

  @override
  ExportState build() {
    final settings = ref.read(currentSettingsProvider);
    final doc = ref.watch(documentProvider(documentId)).value;
    return ExportState(
      quality: settings.exportQuality,
      pageSize: settings.defaultPageSize,
      pageCount: doc?.pageCount ?? 1,
      sourceBytes: _sizeOf(doc),
    );
  }

  static int _sizeOf(Document? doc) {
    if (doc == null) return 0;
    var total = 0;
    for (final page in doc.pages) {
      try {
        total += File(page.processedPath).lengthSync();
      } on FileSystemException {
        // missing file: ignore in the estimate
      }
    }
    return total;
  }

  void setFormat(ExportFormat f) => state = state.copyWith(format: f);

  void setQuality(int q) => state = state.copyWith(quality: q);

  void setPageSize(PageSize s) => state = state.copyWith(pageSize: s);

  void setRange(ExportRange r) => state = state.copyWith(range: r);

  void setCustom(PageRange r) => state = state.copyWith(range: ExportRange.custom, custom: r);

  ExportOptions _options(int? currentPage) {
    final range = switch (state.range) {
      ExportRange.all => null,
      ExportRange.current => PageRange.single(currentPage ?? 1),
      ExportRange.custom => state.custom,
    };
    return ExportOptions(format: state.format, quality: state.quality, pageSize: state.pageSize, pageRange: range);
  }

  /// Exports and lets the user save the files. Returns the saved count.
  Future<Result<int>> saveToDevice({int? currentPage}) async {
    state = state.copyWith(working: true);
    final r = await ref.read(saveExportProvider)(documentId, _options(currentPage));
    state = state.copyWith(working: false);
    return r;
  }

  /// Exports and opens the share sheet.
  Future<Result<void>> share({int? currentPage, String? subject}) async {
    state = state.copyWith(working: true);
    final r = await ref.read(shareDocumentProvider)(documentId, _options(currentPage), subject: subject);
    state = state.copyWith(working: false);
    return r;
  }
}

final exportControllerProvider =
    NotifierProvider.autoDispose.family<ExportController, ExportState, String>(ExportController.new);
