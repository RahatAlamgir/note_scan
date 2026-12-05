import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../core/app_button.dart';
import '../../../core/document_tile.dart';
import '../../../core/empty_state.dart';
import '../../../core/section_header.dart';
import '../../scan/controller/import_actions.dart';
import '../controller/recent_documents_controller.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/quick_action_grid.dart';

/// Home tab: search, quick actions and recent documents.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(recentDocumentsProvider).value ?? const [];
    return Scaffold(
      floatingActionButton: docs.isEmpty
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: AppStrings.scanDocument,
              onPressed: () => context.push(AppRoutes.scan),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.photo_camera_outlined, size: 28),
            ),
      body: SafeArea(
        child: Column(
          children: [
            const HomeTopBar(),
            const QuickActionGrid(),
            SectionHeader(
              title: AppStrings.recents,
              actionLabel: docs.isEmpty ? null : AppStrings.viewAll,
              onAction: () => context.go(AppRoutes.files),
            ),
            Expanded(
              child: docs.isEmpty
                  ? EmptyState(
                      title: AppStrings.noDocumentsTitle,
                      body: AppStrings.noDocumentsBody,
                      actions: [
                        AppButton(
                          label: AppStrings.scanDocument,
                          icon: Icons.photo_camera_outlined,
                          onPressed: () => context.push(AppRoutes.scan),
                        ),
                        AppButton(
                          label: AppStrings.importFromGallery,
                          variant: AppButtonVariant.text,
                          onPressed: () => ImportActions.importImages(context, ref),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: 96),
                      itemCount: docs.length,
                      itemBuilder: (_, i) {
                        final d = docs[i];
                        return DocumentTile(
                          name: d.name,
                          subtitle: '${DateFormatter.display(d.createdAt)} · ${AppStrings.pages(d.pageCount)}',
                          imagePath: d.coverThumbnailPath,
                          onTap: () => context.push(AppRoutes.viewerPath(documentId: d.id)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
