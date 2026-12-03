import 'package:material_ui/material_ui.dart';

import '../../../../core/app_strings.dart';
import '../../../core/stub_page.dart';

/// Document screen: title, page grid, bottom actions.
class DocumentPage extends StatelessWidget {
  const DocumentPage({super.key, required this.documentId});

  /// Id of the document being shown.
  final String documentId;

  @override
  Widget build(BuildContext context) => const StubPage(title: AppStrings.document);
}
