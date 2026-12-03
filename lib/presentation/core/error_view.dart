import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';
import 'app_button.dart';

/// Error message with an optional retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.title = AppStrings.errorTitle, required this.message, this.onRetry});

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: context.colors.error),
            const SizedBox(height: AppSpacing.l),
            Text(title, textAlign: TextAlign.center, style: context.texts.titleLarge),
            const SizedBox(height: AppSpacing.s),
            Text(message, textAlign: TextAlign.center, style: context.texts.bodyLarge?.copyWith(color: context.secondaryText)),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: AppStrings.retry, icon: Icons.refresh, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
