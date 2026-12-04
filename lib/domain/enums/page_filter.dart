/// Image filter applied to a scanned page (non-destructive).
enum PageFilter { original, lighten, enhance, blackAndWhite, noShadow }

/// Strength of a filter in percent (0 = no effect, 100 = strongest). Used
/// until the user moves the slider.
const int defaultFilterAmount = 60;
