import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/usecases/documents/save_document.dart';
import '../../../core/app_button.dart';
import '../../../core/rename_dialog.dart';
import '../../document/controller/document_controller.dart';
import '../controller/editor_controller.dart';

/// Back button, document name and "Add" action.
class EditorTopBar extends ConsumerWidget {
  const EditorTopBar({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(editorControllerProvider);
    final savedName = s.documentId == null ? null : ref.watch(documentProvider(s.documentId!)).value?.name;
    final isNew = s.mode == EditMode.newDocument;
    final name = isNew ? (s.documentName ?? SaveDocument.defaultName(DateTime.now())) : (savedName ?? s.documentName ?? '');

    Future<void> rename() async {
      final typed = await RenameDialog.show(context, initialName: name);
      if (typed != null) ref.read(editorControllerProvider.notifier).setName(typed);
    }

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(tooltip: AppStrings.back, onPressed: onBack, icon: const Icon(Icons.arrow_back)),
          Expanded(
            child: InkWell(
              onTap: isNew ? rename : null,
              child: Row(
                children: [
                  Flexible(
                    child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.texts.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w600)),
                  ),
                  if (isNew) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.edit_outlined, size: 18, color: context.secondaryText),
                  ],
                ],
              ),
            ),
          ),
          if (s.mode != EditMode.editDocument)
            AppButton(label: AppStrings.add, variant: AppButtonVariant.text, onPressed: () => context.push(AppRoutes.scanPath(append: true))),
        ],
      ),
    );
  }
}
