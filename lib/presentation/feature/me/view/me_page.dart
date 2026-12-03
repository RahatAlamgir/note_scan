import 'package:material_ui/material_ui.dart';

import '../../../../core/app_strings.dart';
import '../../../core/stub_page.dart';

/// Me tab: settings (theme, quality, storage, about).
class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) =>
      const StubPage(title: AppStrings.tabMe, showAppBar: false);
}
