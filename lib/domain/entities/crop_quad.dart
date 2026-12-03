/// A point inside a page; x and y are between 0 and 1 (fractions of the
/// image width and height), so it does not depend on the image resolution.
class NormalizedPoint {
  const NormalizedPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) => other is NormalizedPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'NormalizedPoint($x, $y)';
}

/// Four crop corners, clockwise from the top-left.
class CropQuad {
  const CropQuad({
    required this.topLeft,
    required this.topRight,
    required this.bottomRight,
    required this.bottomLeft,
  });

  /// The whole page (no crop).
  static const CropQuad full = CropQuad(
    topLeft: NormalizedPoint(0, 0),
    topRight: NormalizedPoint(1, 0),
    bottomRight: NormalizedPoint(1, 1),
    bottomLeft: NormalizedPoint(0, 1),
  );

  final NormalizedPoint topLeft;
  final NormalizedPoint topRight;
  final NormalizedPoint bottomRight;
  final NormalizedPoint bottomLeft;

  bool get isFull => this == full;

  /// Corners in clockwise order.
  List<NormalizedPoint> get points => [topLeft, topRight, bottomRight, bottomLeft];

  /// The same crop after the page is turned 90 degrees clockwise: a point at
  /// (x, y) moves to (1 - y, x) and the old bottom-left becomes the top-left.
  CropQuad rotatedClockwise() {
    NormalizedPoint turn(NormalizedPoint p) => NormalizedPoint(1 - p.y, p.x);
    return CropQuad(
      topLeft: turn(bottomLeft),
      topRight: turn(topLeft),
      bottomRight: turn(topRight),
      bottomLeft: turn(bottomRight),
    );
  }

  /// Flat list [x0,y0,x1,y1,...] used for storage.
  List<double> toList() => [for (final p in points) ...[p.x, p.y]];

  /// Inverse of [toList]; returns null if [values] is not 8 numbers.
  static CropQuad? fromList(List<double> values) {
    if (values.length != 8) return null;
    return CropQuad(
      topLeft: NormalizedPoint(values[0], values[1]),
      topRight: NormalizedPoint(values[2], values[3]),
      bottomRight: NormalizedPoint(values[4], values[5]),
      bottomLeft: NormalizedPoint(values[6], values[7]),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CropQuad &&
      other.topLeft == topLeft &&
      other.topRight == topRight &&
      other.bottomRight == bottomRight &&
      other.bottomLeft == bottomLeft;

  @override
  int get hashCode => Object.hash(topLeft, topRight, bottomRight, bottomLeft);
}
