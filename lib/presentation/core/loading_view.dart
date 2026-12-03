import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';

/// Centered progress indicator with a short label.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label = AppStrings.loading});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.l),
          Text(label, style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
        ],
      ),
    );
  }
}
