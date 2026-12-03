import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/entities/scan_page.dart';
import '../../../core/page_thumbnail.dart';
import 'add_page_tile.dart';

/// Two-column grid of page thumbnails with numbers and an "Add page" tile.
class PageGrid extends StatelessWidget {
  const PageGrid({super.key, required this.pages, required this.onOpen, required this.onMenu, required this.onAdd});

  final List<ScanPage> pages;

  /// Tap on a page (index in the list).
  final ValueChanged<int> onOpen;

  /// Long press on a page.
  final ValueChanged<int> onMenu;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.m, AppSpacing.xl, AppSpacing.xl),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.l,
        crossAxisSpacing: AppSpacing.l,
        childAspectRatio: 0.68,
      ),
      itemCount: pages.length + 1,
      itemBuilder: (_, i) {
        if (i == pages.length) return AddPageTile(onTap: onAdd);
        return InkWell(
          onTap: () => onOpen(i),
          onLongPress: () => onMenu(i),
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: Column(
            children: [
              Expanded(
                child: SizedBox.expand(
                  child: PageThumbnail(imagePath: pages[i].thumbnailPath, radius: AppRadius.chip, shadow: true),
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Text((i + 1).toString().padLeft(2, '0'), style: context.texts.titleMedium?.copyWith(fontSize: 14)),
            ],
          ),
        );
      },
    );
  }
}
