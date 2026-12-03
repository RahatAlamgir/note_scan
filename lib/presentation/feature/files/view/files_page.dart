import 'package:material_ui/material_ui.dart';

import '../../../../core/app_strings.dart';
import '../../../core/stub_page.dart';

/// Files tab: folders and all documents.
class FilesPage extends StatelessWidget {
  const FilesPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const StubPage(title: AppStrings.tabFiles, showAppBar: false);
}
