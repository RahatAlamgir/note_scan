import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../core/app_button.dart';
import '../../../core/bottom_action_bar.dart';
import '../../../core/confirm_dialog.dart';
import '../../../core/document_grid_card.dart';
import '../../../core/document_tile.dart';
import '../../../core/empty_state.dart';
import '../../../core/feedback.dart';
import '../../../core/move_to_folder_sheet.dart';
import '../controller/files_controller.dart';
import '../widgets/files_action_tiles.dart';
import '../widgets/files_header.dart';
import '../widgets/files_toolbar.dart';
import '../widgets/folder_row.dart';

/// Files tab: folders and all documents with sort, grid/list and select.
class FilesPage extends ConsumerWidget {
  const FilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(filesControllerProvider);
    final c = ref.read(filesControllerProvider.notifier);
    final docs = ref.watch(visibleDocumentsProvider).value ?? const [];
    final searching = s.searching && s.query.trim().isNotEmpty;

    void open(String id) => context.push(AppRoutes.viewerPath(documentId: id));

    Future<void> moveSelected() async {
      final folderId = await MoveToFolderSheet.show(context);
      if (folderId == null || !context.mounted) return;
      final result = await ref.read(moveToFolderProvider)(s.selectedIds.toList(), folderId);
      if (!context.mounted) return;
      if (Notice.check(context, result)) c.cancelSelect();
    }

    Future<void> deleteSelected() async {
      final ok = await ConfirmDialog.show(
        context,
        title: AppStrings.deleteTitle,
        body: AppStrings.selectedCount(s.selectedIds.length),
        confirmLabel: AppStrings.delete,
        destructive: true,
        icon: Icons.delete_outline,
      );
      if (!ok || !context.mounted) return;
      final result = await ref.read(deleteDocumentProvider)(s.selectedIds.toList());
      if (!context.mounted) return;
      if (Notice.check(context, result)) c.cancelSelect();
    }

    return Scaffold(
      floatingActionButton: s.selectMode
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: AppStrings.scanDocument,
              onPressed: () => context.push(AppRoutes.scan),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.photo_camera_outlined, size: 28),
            ),
      bottomNavigationBar: s.selectMode
          ? BottomActionBar(
              actions: [
                BottomAction(icon: Icons.drive_file_move_outlined, label: AppStrings.moveToFolder, onTap: s.selectedIds.isEmpty ? null : moveSelected),
                BottomAction(icon: Icons.delete_outline, label: AppStrings.delete, onTap: s.selectedIds.isEmpty ? null : deleteSelected),
              ],
            )
          : null,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: FilesHeader()),
            if (!s.searching) ...[
              const SliverToBoxAdapter(child: FilesActionTiles()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
              const SliverToBoxAdapter(child: FolderRow()),
            ],
            const SliverToBoxAdapter(child: FilesToolbar()),
            if (docs.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: searching
                    ? const EmptyState(title: AppStrings.noResultsTitle, body: AppStrings.noResultsBody)
                    : EmptyState(
                        title: AppStrings.noDocumentsTitle,
                        body: AppStrings.noDocumentsBody,
                        actions: [
                          AppButton(label: AppStrings.scanDocument, icon: Icons.photo_camera_outlined, onPressed: () => context.push(AppRoutes.scan)),
                        ],
                      ),
              )
            else if (s.gridView)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.s, AppSpacing.xl, 96),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.l,
                    crossAxisSpacing: AppSpacing.l,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i];
                    return DocumentGridCard(
                      name: d.name,
                      subtitle: '${DateFormatter.display(d.createdAt)} · ${AppStrings.pages(d.pageCount)}',
                      imagePath: d.coverThumbnailPath,
                      showCheck: s.selectMode,
                      selected: s.selectedIds.contains(d.id),
                      onTap: () => s.selectMode ? c.toggleSelected(d.id) : open(d.id),
                      onLongPress: () => s.selectMode ? c.toggleSelected(d.id) : c.startSelect(d.id),
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 96),
                sliver: SliverList.builder(
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i];
                    return DocumentTile(
                      name: d.name,
                      subtitle: '${DateFormatter.display(d.createdAt)} · ${AppStrings.pages(d.pageCount)}',
                      imagePath: d.coverThumbnailPath,
                      selected: s.selectedIds.contains(d.id),
                      onSelectedChanged: s.selectMode ? (_) => c.toggleSelected(d.id) : null,
                      onTap: () => s.selectMode ? c.toggleSelected(d.id) : open(d.id),
                      onLongPress: () => s.selectMode ? c.toggleSelected(d.id) : c.startSelect(d.id),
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
