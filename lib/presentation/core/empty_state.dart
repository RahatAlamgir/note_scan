import 'package:material_ui/material_ui.dart';

import '../../core/app_spacing.dart';
import '../../core/app_theme_ext.dart';
import 'page_thumbnail.dart';

/// Centered empty state: stacked-paper illustration, title, body, actions.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.body, this.actions = const [], this.showIllustration = true});

  final String title;
  final String body;
  final List<Widget> actions;
  final bool showIllustration;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: AppSpacing.xxl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIllustration) ...[
                SizedBox(
                  width: 132,
                  height: 132,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 8,
                        top: 18,
                        child: Transform.rotate(angle: -0.14, child: const SizedBox(width: 84, height: 108, child: PageThumbnail())),
                      ),
                      Positioned(
                        left: 40,
                        top: 6,
                        child: Transform.rotate(angle: 0.1, child: const SizedBox(width: 84, height: 108, child: PageThumbnail(shadow: true))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              Text(title, textAlign: TextAlign.center, style: context.texts.titleLarge),
              const SizedBox(height: AppSpacing.s),
              Text(body,
                  textAlign: TextAlign.center,
                  style: context.texts.bodyLarge?.copyWith(color: context.secondaryText, height: 1.45)),
              if (actions.isNotEmpty) const SizedBox(height: AppSpacing.xl),
              for (final a in actions) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: a),
            ],
          ),
        ),
      ),
    );
  }
}
