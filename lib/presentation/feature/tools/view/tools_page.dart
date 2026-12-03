import 'package:material_ui/material_ui.dart';

import '../../../../core/app_strings.dart';
import '../../../core/stub_page.dart';

/// Tools tab: grid of scan, import and convert tools.
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const StubPage(title: AppStrings.tabTools, showAppBar: false);
}
