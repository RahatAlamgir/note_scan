import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_theme_ext.dart';

/// Visual style of an [AppButton].
enum AppButtonVariant { filled, tonal, outlined, text }

/// Pill-shaped button with four variants (filled, tonal, outlined, text).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.expand = false,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// Stretch to the full width of the parent.
  final bool expand;

  /// Optional override for text/icon colour (e.g. destructive actions).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final size = Size(expand ? double.infinity : 0, AppSpacing.touch);
    final Widget? iconWidget = icon == null ? null : Icon(icon, size: 20);
    final button = switch (variant) {
      AppButtonVariant.filled => _make(
          (child, ic) => ic == null
              ? FilledButton(onPressed: onPressed, style: FilledButton.styleFrom(minimumSize: size), child: child)
              : FilledButton.icon(onPressed: onPressed, style: FilledButton.styleFrom(minimumSize: size), icon: ic, label: child),
          iconWidget),
      AppButtonVariant.tonal => _make(
          (child, ic) => ic == null
              ? FilledButton.tonal(
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(
                      minimumSize: size, backgroundColor: context.colors.primaryContainer, foregroundColor: context.colors.onSurface),
                  child: child)
              : FilledButton.tonalIcon(
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(
                      minimumSize: size, backgroundColor: context.colors.primaryContainer, foregroundColor: context.colors.onSurface),
                  icon: ic,
                  label: child),
          iconWidget),
      AppButtonVariant.outlined => _make(
          (child, ic) {
            final style = OutlinedButton.styleFrom(
              minimumSize: size,
              shape: const StadiumBorder(),
              foregroundColor: color ?? context.colors.onSurface,
              side: BorderSide(color: context.colors.outline, width: 1.5),
            );
            return ic == null
                ? OutlinedButton(onPressed: onPressed, style: style, child: child)
                : OutlinedButton.icon(onPressed: onPressed, style: style, icon: ic, label: child);
          },
          iconWidget),
      AppButtonVariant.text => _make(
          (child, ic) {
            final style = TextButton.styleFrom(
              minimumSize: Size(0, size.height),
              foregroundColor: color ?? context.primaryText,
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            );
            return ic == null
                ? TextButton(onPressed: onPressed, style: style, child: child)
                : TextButton.icon(onPressed: onPressed, style: style, icon: ic, label: child);
          },
          iconWidget),
    };
    return button;
  }

  Widget _make(Widget Function(Widget child, Widget? icon) build, Widget? icon) => build(Text(label), icon);
}
