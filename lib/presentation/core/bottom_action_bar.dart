import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_theme_ext.dart';
import 'app_button.dart';

/// One icon + label action in a [BottomActionBar].
class BottomAction {
  const BottomAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
}

/// Bar at the bottom of a screen: icon actions plus one primary button.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.actions, this.primaryLabel, this.primaryIcon, this.onPrimary});

  final List<BottomAction> actions;
  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.lineColor)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            child: Row(
              children: [
                for (final a in actions)
                  Expanded(
                    child: InkWell(
                      onTap: a.onTap,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(a.icon, color: context.colors.onSurface),
                          const SizedBox(height: 2),
                          Text(a.label, style: context.texts.labelSmall),
                        ],
                      ),
                    ),
                  ),
                if (primaryLabel != null) ...[
                  const SizedBox(width: AppSpacing.s),
                  AppButton(label: primaryLabel!, icon: primaryIcon, onPressed: onPrimary),
                  const SizedBox(width: AppSpacing.s),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
