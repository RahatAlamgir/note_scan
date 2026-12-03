import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../core/app_theme_ext.dart';

/// Small thumbnail of the last page with the number of pages taken.
class PageCounterThumb extends StatelessWidget {
  const PageCounterThumb({super.key, required this.path, required this.count});

  final String path;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 56,
          height: 72,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            cacheWidth: 160,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: Color(0xFF444444)),
          ),
        ),
        Positioned(
          top: -10,
          right: -10,
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.primary,
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: context.colors.onPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
