import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/bottom_action_bar.dart';
import '../../../core/confirm_dialog.dart';
import '../../../core/move_to_folder_sheet.dart';
import '../../../core/rename_dialog.dart';
import '../../export/widgets/export_sheet.dart';
import '../controller/document_controller.dart';
import '../widgets/page_grid.dart';

/// Document screen: title, page grid and bottom actions.
class DocumentPage extends ConsumerWidget {
  const DocumentPage({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(documentControllerProvider(documentId));
    final c = ref.read(documentControllerProvider(documentId).notifier);

    Future<void> rename() async {
      final name = await RenameDialog.show(context, initialName: s.name);
      if (name != null) c.rename(name);
    }

    Future<void> delete() async {
      final ok = await ConfirmDialog.show(
        context,
        title: AppStrings.deleteTitle,
        body: AppStrings.deleteBody(s.name, s.pageCount),
        confirmLabel: AppStrings.delete,
        destructive: true,
        icon: Icons.delete_outline,
      );
      if (ok && context.mounted) context.pop();
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: AppStrings.back, onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.home), icon: const Icon(Icons.arrow_back)),
        titleSpacing: 0,
        title: InkWell(
          onTap: rename,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: Row(
            children: [
              Flexible(child: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w600))),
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
                  await context.push(AppRoutes.viewer);
                case 'rename':
                  await rename();
                case 'move':
                  await MoveToFolderSheet.show(context);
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
              child: Text(AppStrings.documentMeta(s.pageCount, '2.4 MB', s.dateLabel),
                  style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
            ),
          ),
          Expanded(child: PageGrid(pageCount: s.pageCount)),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        actions: [
          BottomAction(icon: Icons.photo_camera_outlined, label: AppStrings.add, onTap: () => context.push(AppRoutes.scan)),
          BottomAction(icon: Icons.edit_outlined, label: AppStrings.edit, onTap: () => context.push(AppRoutes.editor)),
          BottomAction(icon: Icons.ios_share, label: AppStrings.share, onTap: () => ExportSheet.show(context)),
        ],
        primaryLabel: AppStrings.export,
        primaryIcon: Icons.picture_as_pdf_outlined,
        onPrimary: () => ExportSheet.show(context),
      ),
    );
  }
}
