import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/file_utils.dart';
import '../../../../domain/entities/document.dart';
import '../../../core/bottom_action_bar.dart';
import '../../../core/confirm_dialog.dart';
import '../../../core/feedback.dart';
import '../../../core/move_to_folder_sheet.dart';
import '../../../core/rename_dialog.dart';
import '../../editor/controller/editor_controller.dart';
import '../../export/widgets/export_sheet.dart';
import '../controller/document_controller.dart';
import '../widgets/page_grid.dart';

/// Document screen: title, page grid and bottom actions.
class DocumentPage extends ConsumerWidget {
  const DocumentPage({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(documentProvider(documentId));
    final doc = async.value;
    if (doc == null) {
      // Loading, or the document was deleted.
      return Scaffold(
        appBar: AppBar(leading: IconButton(tooltip: AppStrings.back, onPressed: () => _back(context), icon: const Icon(Icons.arrow_back))),
        body: Center(child: async.isLoading ? const CircularProgressIndicator() : const Text(AppStrings.documentMissing)),
      );
    }
    final size = ref.watch(documentSizeProvider(documentId)).value;

    Future<void> rename() async {
      final name = await RenameDialog.show(context, initialName: doc.name);
      if (name == null || !context.mounted) return;
      final r = await ref.read(renameDocumentProvider)(doc.id, name);
      if (context.mounted) Notice.check(context, r);
    }

    Future<void> delete() async {
      final ok = await ConfirmDialog.show(
        context,
        title: AppStrings.deleteTitle,
        body: AppStrings.deleteBody(doc.name, doc.pageCount),
        confirmLabel: AppStrings.delete,
        destructive: true,
        icon: Icons.delete_outline,
      );
      if (!ok || !context.mounted) return;
      final result = await ref.read(deleteDocumentProvider)([doc.id]);
      if (context.mounted && Notice.check(context, result)) _back(context);
    }

    Future<void> move() async {
      final folderId = await MoveToFolderSheet.show(context, selectedId: doc.folderId);
      if (folderId == null || !context.mounted) return;
      final r = await ref.read(moveToFolderProvider)([doc.id], folderId);
      if (context.mounted) Notice.check(context, r);
    }

    void edit(int index) {
      ref.read(editorControllerProvider.notifier).startEdit(doc, index: index);
      context.push(AppRoutes.editor);
    }

    void export() => ExportSheet.show(context, documentId: doc.id, documentName: doc.name);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: AppStrings.back, onPressed: () => _back(context), icon: const Icon(Icons.arrow_back)),
        titleSpacing: 0,
        title: InkWell(
          onTap: rename,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: Row(
            children: [
              Flexible(child: Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w600))),
              const SizedBox(width: 6),
              Icon(Icons.edit_outlined, size: 18, color: context.secondaryText),
            ],
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: AppStrings.more,
            onSelected: (v) async {
              switch (v) {
                case 'view':
                  await context.push(AppRoutes.viewerPath(documentId: doc.id));
                case 'rename':
                  await rename();
                case 'move':
                  await move();
                case 'delete':
                  await delete();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'view', child: Text(AppStrings.viewAsPdf)),
              PopupMenuItem(value: 'rename', child: Text(AppStrings.rename)),
              PopupMenuItem(value: 'move', child: Text(AppStrings.moveToFolder)),
              PopupMenuItem(value: 'delete', child: Text(AppStrings.delete)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(AppStrings.documentMeta(doc.pageCount, FileUtils.formatBytes(size ?? 0), DateFormatter.display(doc.createdAt)),
                  style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
            ),
          ),
          Expanded(
            child: PageGrid(
              pages: doc.pages,
              onOpen: edit,
              onMenu: (i) => _pageMenu(context, ref, doc, i),
              onAdd: () => context.push(AppRoutes.scanPath(documentId: doc.id)),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        actions: [
          BottomAction(icon: Icons.photo_camera_outlined, label: AppStrings.add, onTap: () => context.push(AppRoutes.scanPath(documentId: doc.id))),
          BottomAction(icon: Icons.edit_outlined, label: AppStrings.edit, onTap: doc.pages.isEmpty ? null : () => edit(0)),
          BottomAction(icon: Icons.ios_share, label: AppStrings.share, onTap: doc.pages.isEmpty ? null : export),
        ],
        primaryLabel: AppStrings.export,
        primaryIcon: Icons.description_outlined,
        onPrimary: doc.pages.isEmpty ? null : export,
      ),
    );
  }

  void _back(BuildContext context) => context.canPop() ? context.pop() : context.go(AppRoutes.home);

  /// Long-press menu of a page: move earlier / later, delete.
  Future<void> _pageMenu(BuildContext context, WidgetRef ref, Document doc, int index) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0) ListTile(leading: const Icon(Icons.arrow_back), title: const Text(AppStrings.moveEarlier), onTap: () => Navigator.of(ctx).pop('earlier')),
            if (index < doc.pages.length - 1)
              ListTile(leading: const Icon(Icons.arrow_forward), title: const Text(AppStrings.moveLater), onTap: () => Navigator.of(ctx).pop('later')),
            ListTile(leading: const Icon(Icons.delete_outline), title: const Text(AppStrings.deletePage), onTap: () => Navigator.of(ctx).pop('delete')),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final ids = [for (final p in doc.pages) p.id];
    switch (choice) {
      case 'earlier' || 'later':
        final to = choice == 'earlier' ? index - 1 : index + 1;
        ids.insert(to, ids.removeAt(index));
        final r = await ref.read(reorderPagesProvider)(doc.id, ids);
        if (context.mounted) Notice.check(context, r);
      case 'delete':
        final ok = await ConfirmDialog.show(
          context,
          title: AppStrings.deleteTitle,
          body: AppStrings.deletePage,
          confirmLabel: AppStrings.delete,
          destructive: true,
          icon: Icons.delete_outline,
        );
        if (!ok || !context.mounted) return;
        final r = await ref.read(deletePageProvider)(doc.pages[index].id);
        if (context.mounted) Notice.check(context, r);
    }
  }
}
