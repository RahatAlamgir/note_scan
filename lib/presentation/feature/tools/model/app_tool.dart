import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../scan/controller/import_actions.dart';

/// What a tool does when tapped.
enum ToolKind { scan, importImages, importFile, soon }

/// A tool tile (icon + label) used on Home and Tools.
class AppTool {
  const AppTool({required this.label, required this.icon, required this.kind});

  final String label;
  final IconData icon;
  final ToolKind kind;

  /// Disabled tile with a "Soon" badge.
  bool get comingSoon => kind == ToolKind.soon;

  /// Runs the tool.
  Future<void> run(BuildContext context, WidgetRef ref) async {
    switch (kind) {
      case ToolKind.scan:
        await context.push(AppRoutes.scan);
      case ToolKind.importImages:
        await ImportActions.importImages(context, ref);
      case ToolKind.importFile:
        await ImportActions.importFile(context, ref);
      case ToolKind.soon:
        break;
    }
  }

  static const List<AppTool> homeQuickActions = [
    AppTool(label: AppStrings.smartScan, icon: Icons.document_scanner_outlined, kind: ToolKind.scan),
    AppTool(label: AppStrings.importImages, icon: Icons.image_outlined, kind: ToolKind.importImages),
    AppTool(label: AppStrings.importFiles, icon: Icons.drive_folder_upload_outlined, kind: ToolKind.importFile),
    AppTool(label: AppStrings.extractText, icon: Icons.text_fields, kind: ToolKind.soon),
  ];

  static const List<AppTool> scanTools = [
    AppTool(label: AppStrings.idCards, icon: Icons.badge_outlined, kind: ToolKind.scan),
    AppTool(label: AppStrings.extractText, icon: Icons.text_fields, kind: ToolKind.soon),
    AppTool(label: AppStrings.book, icon: Icons.menu_book_outlined, kind: ToolKind.scan),
    AppTool(label: AppStrings.whiteboard, icon: Icons.co_present_outlined, kind: ToolKind.scan),
    AppTool(label: AppStrings.timestamp, icon: Icons.schedule, kind: ToolKind.soon),
    AppTool(label: AppStrings.signature, icon: Icons.draw_outlined, kind: ToolKind.soon),
  ];

  static const List<AppTool> importTools = [
    AppTool(label: AppStrings.importImages, icon: Icons.image_outlined, kind: ToolKind.importImages),
    AppTool(label: AppStrings.importFiles, icon: Icons.drive_folder_upload_outlined, kind: ToolKind.importFile),
  ];

  // "Images to PDF" and "PDF to images" both open the editor with the pages;
  // saving the document and exporting it as PDF or PNG/JPG does the conversion.
  static const List<AppTool> convertTools = [
    AppTool(label: AppStrings.imagesToPdf, icon: Icons.picture_as_pdf_outlined, kind: ToolKind.importImages),
    AppTool(label: AppStrings.pdfToImages, icon: Icons.photo_library_outlined, kind: ToolKind.importFile),
    AppTool(label: AppStrings.compressPdf, icon: Icons.compress, kind: ToolKind.soon),
    AppTool(label: AppStrings.toWord, icon: Icons.description_outlined, kind: ToolKind.soon),
  ];
}
