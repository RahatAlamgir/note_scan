import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import 'app_button.dart';

/// Section title with an optional text action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.m, AppSpacing.s, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (actionLabel != null)
            AppButton(label: actionLabel!, onPressed: onAction, variant: AppButtonVariant.text, icon: Icons.chevron_right),
        ],
      ),
    );
  }
}
