import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/placeholder/placeholder_providers.dart';
import '../widgets/settings_tile.dart';
import '../widgets/storage_card.dart';
import '../widgets/theme_selector.dart';

/// Me tab: settings (theme, page size, quality, storage, about).
class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.m, AppSpacing.xl, AppSpacing.xxl),
          children: [
            Text(AppStrings.meTitle, style: context.texts.headlineMedium),
            const SizedBox(height: AppSpacing.l),
            const ThemeSelector(),
            const SizedBox(height: AppSpacing.l),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SettingsTile(icon: Icons.description_outlined, title: AppStrings.defaultPageSize, value: 'A4', onTap: () => context.push(AppRoutes.export)),
                  const Divider(height: 1),
                  SettingsTile(icon: Icons.tune, title: AppStrings.exportQuality, value: AppStrings.qualityHigh, onTap: () => context.push(AppRoutes.export)),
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
                  SettingsTile(icon: Icons.shield_outlined, title: AppStrings.privacy, onTap: () {}),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                title: const Text(AppStrings.previewEmpty),
                value: ref.watch(emptyPreviewProvider),
                onChanged: ref.read(emptyPreviewProvider.notifier).set,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
