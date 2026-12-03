import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_spacing.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_theme_ext.dart';
import '../../../core/app_button.dart';

/// Friendly explainer shown before the first camera permission request.
class CameraPermissionView extends StatelessWidget {
  const CameraPermissionView({super.key, required this.onAllow});

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: IconButton(tooltip: AppStrings.back, onPressed: () => context.pop(), icon: const Icon(Icons.close))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(color: context.colors.primaryContainer, shape: BoxShape.circle),
                child: Icon(Icons.photo_camera_outlined, size: 52, color: context.primaryText),
              ),
              const SizedBox(height: 28),
              Text(AppStrings.cameraPermissionTitle, style: context.texts.headlineMedium?.copyWith(fontSize: 24)),
              const SizedBox(height: AppSpacing.m),
              Text(AppStrings.cameraPermissionBody,
                  textAlign: TextAlign.center, style: context.texts.bodyLarge?.copyWith(color: context.secondaryText, height: 1.5)),
              const SizedBox(height: 32),
              AppButton(label: AppStrings.allowCamera, expand: true, onPressed: onAllow),
              const SizedBox(height: AppSpacing.s),
              AppButton(
                label: AppStrings.importFromGalleryInstead,
                variant: AppButtonVariant.text,
                onPressed: () => context.go(AppRoutes.files),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
