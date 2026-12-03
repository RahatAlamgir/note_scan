import 'package:material_ui/material_ui.dart';

import '../../core/app_strings.dart';
import '../../domain/enums/page_filter.dart';

/// UI side of [PageFilter]: display label and a preview [ColorFilter].
extension PageFilterStyle on PageFilter {
  /// Name shown under the filter thumbnail.
  String get label => switch (this) {
        PageFilter.original => AppStrings.filterOriginal,
        PageFilter.lighten => AppStrings.filterLighten,
        PageFilter.enhance => AppStrings.filterEnhance,
        PageFilter.blackAndWhite => AppStrings.filterBw,
        PageFilter.noShadow => AppStrings.filterNoShadow,
      };

  /// Colour matrix that approximates the filter for on-screen previews.
  ColorFilter? get previewFilter => switch (this) {
        PageFilter.original => null,
        PageFilter.lighten => const ColorFilter.matrix(<double>[
            1.05, 0, 0, 0, 18, //
            0, 1.05, 0, 0, 18,
            0, 0, 1.05, 0, 18,
            0, 0, 0, 1, 0,
          ]),
        PageFilter.enhance => const ColorFilter.matrix(<double>[
            1.25, 0, 0, 0, -32, //
            0, 1.25, 0, 0, -32,
            0, 0, 1.25, 0, -32,
            0, 0, 0, 1, 0,
          ]),
        PageFilter.blackAndWhite => const ColorFilter.matrix(<double>[
            0.40, 0.78, 0.15, 0, -20, //
            0.40, 0.78, 0.15, 0, -20,
            0.40, 0.78, 0.15, 0, -20,
            0, 0, 0, 1, 0,
          ]),
        PageFilter.noShadow => const ColorFilter.matrix(<double>[
            1.12, 0, 0, 0, 24, //
            0, 1.12, 0, 0, 24,
            0, 0, 1.12, 0, 24,
            0, 0, 0, 1, 0,
          ]),
      };
}
