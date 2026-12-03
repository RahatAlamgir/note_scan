import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import 'export_options_panel.dart';

/// Bottom sheet wrapper around [ExportOptionsPanel].
abstract final class ExportSheet {
  /// Opens the export options as a modal bottom sheet.
  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
        builder: (_) => const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
            child: ExportOptionsPanel(),
          ),
        ),
      );
}
