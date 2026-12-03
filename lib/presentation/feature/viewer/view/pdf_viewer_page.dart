import 'package:material_ui/material_ui.dart';

import '../../../../core/app_strings.dart';
import '../../../core/stub_page.dart';

/// Full-screen PDF reader.
class PdfViewerPage extends StatelessWidget {
  const PdfViewerPage({super.key});

  @override
  Widget build(BuildContext context) => const StubPage(title: AppStrings.viewer);
}
