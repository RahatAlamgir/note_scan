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

  /// Colour matrix for on-screen previews at [amount] percent. Same numbers
  /// as `ImageOps.applyFilter`; "No shadow" is only approximated (the saved
  /// page also evens out the lighting, which a colour matrix cannot do).
  ColorFilter? previewFilter(int amount) {
    final s = amount.clamp(0, 100) / 100.0;
    switch (this) {
      case PageFilter.original:
        return null;
      case PageFilter.lighten:
        return _linear(1 + 0.6 * s, 110 * s);
      case PageFilter.enhance:
        final g = 1 + 2.2 * s;
        return _linear(g, 135 * (1 - g) + 30 * s);
      case PageFilter.blackAndWhite:
        final g = 1 + 6 * s;
        final o = 145 * (1 - g);
        return ColorFilter.matrix(<double>[
          g * 0.299, g * 0.587, g * 0.114, 0, o, //
          g * 0.299, g * 0.587, g * 0.114, 0, o,
          g * 0.299, g * 0.587, g * 0.114, 0, o,
          0, 0, 0, 1, 0,
        ]);
      case PageFilter.noShadow:
        final g = 1 + 0.8 * s;
        return _linear(g, 190 * (1 - g) + 90 * s);
    }
  }

  static ColorFilter _linear(double gain, double offset) => ColorFilter.matrix(<double>[
        gain, 0, 0, 0, offset, //
        0, gain, 0, 0, offset,
        0, 0, gain, 0, offset,
        0, 0, 0, 1, 0,
      ]);
}
