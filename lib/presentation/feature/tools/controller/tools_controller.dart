import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_strings.dart';
import '../../../core/placeholder/placeholder_tool.dart';

/// A titled group of tools on the Tools tab.
class ToolSection {
  const ToolSection(this.title, this.tools);

  final String title;
  final List<PlaceholderTool> tools;
}

/// Sections shown on the Tools tab (static until real tools are wired).
final toolSectionsProvider = Provider<List<ToolSection>>((ref) => const [
      ToolSection(AppStrings.toolsScan, PlaceholderTool.scanTools),
      ToolSection(AppStrings.toolsImport, PlaceholderTool.importTools),
      ToolSection(AppStrings.toolsConvert, PlaceholderTool.convertTools),
    ]);
