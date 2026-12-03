import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_strings.dart';
import '../../core/app_theme_ext.dart';
import 'app_button.dart';

/// Yes/no dialog. Use [ConfirmDialog.show]; returns true when confirmed.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.destructive = false,
    this.icon,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final bool destructive;
  final IconData? icon;

  /// Shows the dialog and returns true if the user confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
    bool destructive = false,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(title: title, body: body, confirmLabel: confirmLabel, destructive: destructive, icon: icon),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
      icon: icon == null ? null : Icon(icon, color: destructive ? context.colors.error : context.primaryText),
      title: Text(title),
      content: Text(body, style: context.texts.bodyLarge?.copyWith(color: context.secondaryText, height: 1.45)),
      actions: [
        AppButton(label: AppStrings.cancel, variant: AppButtonVariant.text, onPressed: () => Navigator.of(context).pop(false)),
        AppButton(
          label: confirmLabel,
          variant: AppButtonVariant.text,
          color: destructive ? context.colors.error : null,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
