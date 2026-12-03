import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_colors.dart';
import '../../../../core/app_strings.dart';

/// Close, flash, HD and more buttons above the viewfinder.
class CameraTopBar extends StatelessWidget {
  const CameraTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: AppStrings.closeCamera,
            color: AppColors.onCamera,
            onPressed: () => context.pop(),
            icon: const Icon(Icons.close),
          ),
          Row(
            children: [
              IconButton(tooltip: AppStrings.flashOff, color: AppColors.onCamera, onPressed: () {}, icon: const Icon(Icons.flash_off)),
              IconButton(
                tooltip: 'HD',
                onPressed: () {},
                icon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(border: Border.all(color: AppColors.onCamera, width: 2), borderRadius: BorderRadius.circular(6)),
                  child: const Text('HD', style: TextStyle(color: AppColors.onCamera, fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
              IconButton(tooltip: AppStrings.more, color: AppColors.onCamera, onPressed: () {}, icon: const Icon(Icons.more_vert)),
            ],
          ),
        ],
      ),
    );
  }
}
