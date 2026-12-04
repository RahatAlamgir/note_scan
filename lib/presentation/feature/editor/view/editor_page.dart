import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../core/confirm_dialog.dart';
import '../../../core/feedback.dart';
import '../controller/editor_controller.dart';
import '../widgets/editor_preview.dart';
import '../widgets/editor_toolbar.dart';
import '../widgets/editor_top_bar.dart';
import '../widgets/filter_amount_row.dart';
import '../widgets/filter_strip.dart';
import '../widgets/nothing_to_edit.dart';
import '../widgets/page_pager_row.dart';

/// Page editor: preview, pager, filter strip and toolbar.
class EditorPage extends ConsumerWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.read(editorControllerProvider.notifier);
    final s = ref.watch(editorControllerProvider);

    ref.listen(editorControllerProvider.select((s) => s.message), (_, message) {
      if (message == null) return;
      Notice.message(context, message);
      c.clearMessage();
    });
    // Nothing left to edit (all pages deleted, or opened without a session).
    ref.listen(editorControllerProvider.select((s) => s.pageCount), (_, count) {
      if (count == 0 && context.canPop()) context.pop();
    });

    // Opened without pages (for example after a restart): nothing to edit.
    if (s.pages.isEmpty) return const NothingToEdit();

    final discardable = s.mode != EditMode.editDocument && s.pageCount > 0;

    Future<bool> confirmDiscard() async {
      if (!discardable) return true;
      return ConfirmDialog.show(
        context,
        title: AppStrings.discardTitle,
        body: AppStrings.discardBody,
        confirmLabel: AppStrings.discard,
        destructive: true,
        icon: Icons.delete_outline,
      );
    }

    Future<void> goBack() async {
      if (await confirmDiscard() && context.mounted) {
        context.canPop() ? context.pop() : context.go(AppRoutes.home);
      }
    }

    Future<void> confirmDelete() async {
      final ok = await ConfirmDialog.show(
        context,
        title: AppStrings.deleteTitle,
        body: AppStrings.deletePage,
        confirmLabel: AppStrings.delete,
        destructive: true,
        icon: Icons.delete_outline,
      );
      if (ok) await c.deletePage();
    }

    Future<void> save() async {
      final id = await c.save();
      if (id == null || !context.mounted) return;
      if (s.mode == EditMode.editDocument) {
        context.pop();
      } else {
        context.go(AppRoutes.documentPath(id));
      }
    }

    void retake() => context.push(AppRoutes.scanPath(retake: true));

    return PopScope(
      canPop: !discardable,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goBack();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              EditorTopBar(onBack: goBack),
              Expanded(child: EditorPreview(onDelete: confirmDelete)),
              const PagePagerRow(),
              Material(
                color: Theme.of(context).colorScheme.surface,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.pill))),
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.m),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FilterStrip(),
                      const FilterAmountRow(),
                      EditorToolbar(
                        onRetake: s.mode == EditMode.editDocument ? null : retake,
                        onRotate: c.rotate,
                        onCrop: () {
                          c.beginCrop();
                          context.push(AppRoutes.crop);
                        },
                        onDelete: confirmDelete,
                        onSave: save,
                        saving: s.saving,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
