import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../core/confirm_dialog.dart';
import '../controller/editor_controller.dart';
import '../widgets/editor_preview.dart';
import '../widgets/editor_toolbar.dart';
import '../widgets/editor_top_bar.dart';
import '../widgets/filter_strip.dart';
import '../widgets/page_pager_row.dart';

/// Page editor: preview, pager, filter strip and toolbar.
class EditorPage extends ConsumerWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.read(editorControllerProvider.notifier);

    Future<void> confirmDelete() async {
      final ok = await ConfirmDialog.show(
        context,
        title: AppStrings.deleteTitle,
        body: AppStrings.deletePage,
        confirmLabel: AppStrings.delete,
        destructive: true,
        icon: Icons.delete_outline,
      );
      if (ok) c.deletePage();
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const EditorTopBar(),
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
                    EditorToolbar(onRotate: c.rotate, onDelete: confirmDelete),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
