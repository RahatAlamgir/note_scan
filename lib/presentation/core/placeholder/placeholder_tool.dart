import 'package:material_ui/material_ui.dart';

import '../../../core/app_routes.dart';
import '../../../core/app_strings.dart';

/// A tool tile (icon + label) used on Home and Tools.
class PlaceholderTool {
  const PlaceholderTool({required this.label, required this.icon, this.route, this.comingSoon = false});

  final String label;
  final IconData icon;

  /// Route opened on tap; null when the tool is not wired yet.
  final String? route;

  /// Disabled tile with a "Soon" badge.
  final bool comingSoon;

  static const List<PlaceholderTool> homeQuickActions = [
    PlaceholderTool(label: AppStrings.smartScan, icon: Icons.document_scanner_outlined, route: AppRoutes.scan),
    PlaceholderTool(label: AppStrings.importImages, icon: Icons.image_outlined, route: AppRoutes.files),
    PlaceholderTool(label: AppStrings.importFiles, icon: Icons.drive_folder_upload_outlined, route: AppRoutes.files),
    PlaceholderTool(label: AppStrings.extractText, icon: Icons.text_fields, comingSoon: true),
  ];

  static const List<PlaceholderTool> scanTools = [
    PlaceholderTool(label: AppStrings.idCards, icon: Icons.badge_outlined, route: AppRoutes.scan),
    PlaceholderTool(label: AppStrings.extractText, icon: Icons.text_fields, comingSoon: true),
    PlaceholderTool(label: AppStrings.book, icon: Icons.menu_book_outlined, route: AppRoutes.scan),
    PlaceholderTool(label: AppStrings.whiteboard, icon: Icons.co_present_outlined, route: AppRoutes.scan),
    PlaceholderTool(label: AppStrings.timestamp, icon: Icons.schedule, route: AppRoutes.scan),
    PlaceholderTool(label: AppStrings.signature, icon: Icons.draw_outlined, route: AppRoutes.files),
  ];

  static const List<PlaceholderTool> importTools = [
    PlaceholderTool(label: AppStrings.importImages, icon: Icons.image_outlined, route: AppRoutes.files),
    PlaceholderTool(label: AppStrings.importFiles, icon: Icons.drive_folder_upload_outlined, route: AppRoutes.files),
  ];

  static const List<PlaceholderTool> convertTools = [
    PlaceholderTool(label: AppStrings.imagesToPdf, icon: Icons.picture_as_pdf_outlined, route: AppRoutes.export),
    PlaceholderTool(label: AppStrings.pdfToImages, icon: Icons.photo_library_outlined, route: AppRoutes.export),
    PlaceholderTool(label: AppStrings.compressPdf, icon: Icons.compress, route: AppRoutes.export),
    PlaceholderTool(label: AppStrings.toWord, icon: Icons.description_outlined, comingSoon: true),
  ];
}
