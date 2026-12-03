import 'package:material_ui/material_ui.dart';

import '../../../../core/app_strings.dart';
import '../../../core/stub_page.dart';

/// Crop screen with four draggable corner handles.
class CropPage extends StatelessWidget {
  const CropPage({super.key});

  @override
  Widget build(BuildContext context) => const StubPage(title: AppStrings.crop);
}
