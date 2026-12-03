import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_routes.dart';
import '../../../../core/app_strings.dart';
import '../../../../core/app_colors.dart';
import '../../../core/page_thumbnail.dart';

/// Thumbnail of the last capture with a count badge and a "Modify" button.
class PageCounterBadge extends StatelessWidget {
  const PageCounterBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 56,
              height: 72,
              decoration: BoxDecoration(border: Border.all(color: AppColors.onCamera, width: 2), borderRadius: BorderRadius.circular(8)),
              child: const PageThumbnail(bordered: false),
            ),
            Positioned(
              top: -10,
              right: -10,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: scheme.primary,
                child: Text('$count', style: TextStyle(color: scheme.onPrimary, fontSize: 13, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => context.push(AppRoutes.editor),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text(AppStrings.modify, style: TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}
