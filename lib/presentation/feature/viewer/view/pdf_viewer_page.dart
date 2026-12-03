import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/bottom_action_bar.dart';
import '../../../core/page_thumbnail.dart';
import '../../export/widgets/export_sheet.dart';
import '../controller/viewer_controller.dart';
import '../widgets/page_thumbnail_strip.dart';

/// Full-screen PDF reader (placeholder pages until Phase 5).
class PdfViewerPage extends ConsumerStatefulWidget {
  const PdfViewerPage({super.key});

  @override
  ConsumerState<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends ConsumerState<PdfViewerPage> {
  final PageController _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(viewerControllerProvider);
    final c = ref.read(viewerControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: AppStrings.back, onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back)),
        title: const Text('Math Notes 03-12-2026.pdf', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(tooltip: AppStrings.share, onPressed: () => ExportSheet.show(context), icon: const Icon(Icons.ios_share)),
          IconButton(tooltip: AppStrings.more, onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: context.softFill,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pages,
                    scrollDirection: Axis.vertical,
                    itemCount: s.pageCount,
                    onPageChanged: c.setPage,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: const Center(child: AspectRatio(aspectRatio: 0.72, child: PageThumbnail(radius: 6, shadow: true, bordered: false))),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.l,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xD11C1B1F), borderRadius: BorderRadius.circular(18)),
                        child: Text(AppStrings.pageXofY(s.pageIndex + 1, s.pageCount),
                            style: context.texts.labelMedium?.copyWith(color: const Color(0xFFFFFFFF), fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ColoredBox(
            color: context.colors.surface,
            child: PageThumbnailStrip(
              pageCount: s.pageCount,
              current: s.pageIndex,
              onSelected: (i) => _pages.animateToPage(i, duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        actions: [
          BottomAction(icon: Icons.grid_view_outlined, label: AppStrings.pagesLabel, onTap: () {}),
          BottomAction(icon: Icons.zoom_in, label: AppStrings.zoom, onTap: () {}),
        ],
        primaryLabel: AppStrings.sharePdf,
        primaryIcon: Icons.ios_share,
        onPrimary: () => ExportSheet.show(context),
      ),
    );
  }
}
