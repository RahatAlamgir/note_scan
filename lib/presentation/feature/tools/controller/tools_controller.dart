import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_strings.dart';
import '../model/app_tool.dart';

/// A titled group of tools on the Tools tab.
class ToolSection {
  const ToolSection(this.title, this.tools);

  final String title;
  final List<AppTool> tools;
}

/// Sections shown on the Tools tab.
final toolSectionsProvider = Provider<List<ToolSection>>((ref) => const [
      ToolSection(AppStrings.toolsScan, AppTool.scanTools),
      ToolSection(AppStrings.toolsImport, AppTool.importTools),
      ToolSection(AppStrings.toolsConvert, AppTool.convertTools),
    ]);
