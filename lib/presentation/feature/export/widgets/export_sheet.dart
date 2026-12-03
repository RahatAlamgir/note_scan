import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import 'export_options_panel.dart';

/// Bottom sheet wrapper around [ExportOptionsPanel].
abstract final class ExportSheet {
  /// Opens the export options as a modal bottom sheet.
  static Future<void> show(BuildContext context, {required String documentId, String? documentName, int? currentPage}) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: false,
        isScrollControlled: true,
        barrierColor: const Color(0x85000000),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 10, AppSpacing.xl, AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ExportOptionsPanel(documentId: documentId, documentName: documentName, currentPage: currentPage),
              ],
            ),
          ),
        ),
      );
}
