import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../widgets/export_options_panel.dart';

/// Full-page export options (opened from Tools and Settings).
class ExportPage extends StatelessWidget {
  const ExportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: IconButton(tooltip: AppStrings.back, onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back))),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.s, AppSpacing.xl, AppSpacing.xxl),
          child: ExportOptionsPanel(),
        ),
      ),
    );
  }
}
