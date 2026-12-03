import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/page_thumbnail.dart';
import 'add_page_tile.dart';

/// Two-column grid of page thumbnails with numbers and an "Add page" tile.
class PageGrid extends StatelessWidget {
  const PageGrid({super.key, required this.pageCount});

  final int pageCount;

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
      itemCount: pageCount + 1,
      itemBuilder: (_, i) {
        if (i == pageCount) return AddPageTile(onTap: () => context.push(AppRoutes.scan));
        return InkWell(
          onTap: () => context.push(AppRoutes.editor),
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: Column(
            children: [
              const Expanded(child: SizedBox.expand(child: PageThumbnail(radius: AppRadius.chip, shadow: true))),
              const SizedBox(height: AppSpacing.s),
              Text((i + 1).toString().padLeft(2, '0'), style: context.texts.titleMedium?.copyWith(fontSize: 14)),
            ],
          ),
        );
      },
    );
  }
}
