import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/entities/export_options.dart';
import '../../../core/bottom_action_bar.dart';
import '../../../core/feedback.dart';
import '../../document/controller/document_controller.dart';
import '../../export/widgets/export_sheet.dart';
import '../widgets/page_thumbnail_strip.dart';

/// Full-screen PDF reader. Opens the PDF of a saved document ([documentId])
/// or any PDF file on the device ([filePath]).
class PdfViewerPage extends ConsumerStatefulWidget {
  const PdfViewerPage({super.key, this.filePath, this.documentId});

  final String? filePath;
  final String? documentId;

  @override
  ConsumerState<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends ConsumerState<PdfViewerPage> {
  final PdfViewerController _controller = PdfViewerController();
  String? _path;
  String? _error;
  int _page = 1;
  int _pageCount = 0;
  bool _strip = true;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    if (widget.filePath != null) {
      setState(() => _path = widget.filePath);
      return;
    }
    final id = widget.documentId;
    if (id == null) {
      setState(() => _error = AppStrings.documentMissing);
      return;
    }
    final result = await ref.read(exportDocumentProvider)(id, const ExportOptions());
    if (!mounted) return;
    final files = result.valueOrNull;
    setState(() {
      _path = files?.first;
      _error = result.failureOrNull?.message;
    });
  }

  Future<void> _share() async {
    final id = widget.documentId;
    if (id != null) {
      final name = ref.read(documentProvider(id)).value?.name;
      await ExportSheet.show(context, documentId: id, documentName: name, currentPage: _page);
    } else if (_path != null) {
      final r = await ref.read(shareServiceProvider).shareFiles([_path!]);
      if (mounted) Notice.check(context, r);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.documentId == null ? null : ref.watch(documentProvider(widget.documentId!)).value;
    final path = _path;
    final title = doc?.name ?? (path == null ? '' : p.basename(path));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: AppStrings.back, onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back)),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (widget.documentId != null)
            IconButton(
              tooltip: AppStrings.editAndExport,
              onPressed: () => context.push(AppRoutes.documentPath(widget.documentId!)),
              icon: const Icon(Icons.tune),
            ),
          IconButton(tooltip: AppStrings.share, onPressed: path == null ? null : _share, icon: const Icon(Icons.ios_share)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: context.softFill,
              child: _error != null
                  ? Center(child: Text(_error!))
                  : path == null
                      ? const Center(child: CircularProgressIndicator())
                      : Stack(
                          children: [
                            PdfViewer.file(
                              path,
                              controller: _controller,
                              params: PdfViewerParams(
                                backgroundColor: context.softFill,
                                onViewerReady: (document, controller) => setState(() => _pageCount = document.pages.length),
                                onPageChanged: (n) => setState(() => _page = n ?? 1),
                              ),
                            ),
                            if (_pageCount > 0)
                              Positioned(
                                bottom: AppSpacing.l,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: 8),
                                    decoration: BoxDecoration(color: const Color(0xD11C1B1F), borderRadius: BorderRadius.circular(18)),
                                    child: Text(AppStrings.pageXofY(_page, _pageCount),
                                        style: context.texts.labelMedium?.copyWith(color: const Color(0xFFFFFFFF), fontWeight: FontWeight.w600)),
                                  ),
                                ),
                              ),
                          ],
                        ),
            ),
          ),
          if (doc != null && _strip && doc.pages.length > 1)
            ColoredBox(
              color: context.colors.surface,
              child: PageThumbnailStrip(
                imagePaths: [for (final pg in doc.pages) pg.thumbnailPath],
                current: _page - 1,
                onSelected: (i) => _controller.goToPage(pageNumber: i + 1),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        actions: [
          if (doc != null && doc.pages.length > 1)
            BottomAction(icon: Icons.grid_view_outlined, label: AppStrings.pagesLabel, onTap: () => setState(() => _strip = !_strip)),
          BottomAction(icon: Icons.zoom_in, label: AppStrings.zoom, onTap: path == null ? null : () => _controller.zoomUp(loop: true)),
        ],
        primaryLabel: AppStrings.exportPdf,
        primaryIcon: Icons.ios_share,
        onPrimary: path == null ? null : _share,
      ),
    );
  }
}
