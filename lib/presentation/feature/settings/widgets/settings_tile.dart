import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_theme_ext.dart';

/// One settings row: tinted icon, title, optional value and chevron.
class SettingsTile extends StatelessWidget {
  const SettingsTile({super.key, required this.icon, required this.title, this.value, this.onTap, this.trailing});

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  /// Replaces the value/chevron (e.g. a switch).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 56,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: context.colors.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.chip)),
        child: Icon(icon, size: 20, color: context.primaryText),
      ),
      title: Text(title, style: context.texts.bodyLarge),
      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null) Text(value!, style: context.texts.bodyMedium?.copyWith(color: context.secondaryText)),
              if (onTap != null) Icon(Icons.chevron_right, color: context.secondaryText),
            ],
          ),
    );
  }
}
