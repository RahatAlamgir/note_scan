import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/app_segmented.dart';
import '../controller/settings_controller.dart';

/// Light / System / Dark selector (changes the app theme immediately).
class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.appearance.toUpperCase(),
                style: context.texts.labelSmall?.copyWith(color: context.secondaryText, letterSpacing: 0.6, fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.m),
            AppSegmented<ThemeMode>(
              semanticLabel: AppStrings.appearance,
              segments: const [
                AppSegment(value: ThemeMode.light, label: AppStrings.themeLight),
                AppSegment(value: ThemeMode.system, label: AppStrings.themeSystem),
                AppSegment(value: ThemeMode.dark, label: AppStrings.themeDark),
              ],
              selected: mode,
              onChanged: ref.read(themeModeProvider.notifier).setMode,
            ),
          ],
        ),
      ),
    );
  }
}
