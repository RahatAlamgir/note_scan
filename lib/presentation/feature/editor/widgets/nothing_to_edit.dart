import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../core/empty_state.dart';

/// Shown when the editor is opened without any page (for example after the
/// app was restarted on this screen).
class NothingToEdit extends StatelessWidget {
  const NothingToEdit({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: AppStrings.back,
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: const EmptyState(title: AppStrings.nothingToEditTitle, body: AppStrings.nothingToEditBody),
    );
  }
}
