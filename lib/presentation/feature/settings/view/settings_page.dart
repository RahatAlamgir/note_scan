import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../../domain/enums/page_size.dart';
import '../../../core/choice_sheet.dart';
import '../../../core/page_size_label.dart';
import '../controller/settings_controller.dart';
import '../widgets/settings_tile.dart';
import '../widgets/storage_card.dart';
import '../widgets/theme_selector.dart';

/// Me tab: settings (theme, page size, quality, storage, about).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static String _qualityName(int q) => q >= 80 ? AppStrings.qualityHigh : (q >= 60 ? AppStrings.qualityMedium : AppStrings.qualityLow);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(currentSettingsProvider);
    final actions = ref.read(settingsActionsProvider);

    Future<void> pickPageSize() async {
      final picked = await ChoiceSheet.show<PageSize>(
        context,
        title: AppStrings.defaultPageSize,
        options: [for (final p in PageSize.values) (p, p.fullLabel)],
        current: settings.defaultPageSize,
      );
      if (picked != null) await actions.setPageSize(picked);
    }

    Future<void> pickQuality() async {
      final picked = await ChoiceSheet.show<int>(
        context,
        title: AppStrings.exportQuality,
        options: const [(85, '${AppStrings.qualityHigh} · 85%'), (65, '${AppStrings.qualityMedium} · 65%'), (40, '${AppStrings.qualityLow} · 40%')],
        current: settings.exportQuality >= 80 ? 85 : (settings.exportQuality >= 60 ? 65 : 40),
      );
      if (picked != null) await actions.setQuality(picked);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.m, AppSpacing.xl, AppSpacing.xxl),
          children: [
            Text(AppStrings.settingsTitle, style: context.texts.headlineMedium),
            const SizedBox(height: AppSpacing.l),
            const ThemeSelector(),
            const SizedBox(height: AppSpacing.l),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SettingsTile(icon: Icons.description_outlined, title: AppStrings.defaultPageSize, value: settings.defaultPageSize.shortLabel, onTap: pickPageSize),
                  const Divider(height: 1),
                  SettingsTile(icon: Icons.tune, title: AppStrings.exportQuality, value: _qualityName(settings.exportQuality), onTap: pickQuality),
                  const Divider(height: 1),
                  SettingsTile(icon: Icons.folder_outlined, title: AppStrings.manageDocuments, onTap: () => context.go(AppRoutes.files)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            const StorageCard(),
            const SizedBox(height: AppSpacing.l),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  const SettingsTile(icon: Icons.info_outline, title: AppStrings.aboutApp, value: AppStrings.version),
                  const Divider(height: 1),
                  SettingsTile(
                    icon: Icons.lock_outline,
                    title: AppStrings.privacy,
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text(AppStrings.privacy),
                        content: const Text(AppStrings.privacyBody),
                        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppStrings.done))],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
