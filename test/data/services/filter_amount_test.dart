import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:note_scan/data/services/image_ops.dart';
import 'package:note_scan/domain/entities/app_settings.dart';
import 'package:note_scan/domain/enums/page_filter.dart';

img.Image _grey(int v, {int size = 16}) {
  final im = img.Image(width: size, height: size);
  for (final p in im) {
    p
      ..r = v
      ..g = v
      ..b = v
      ..a = 255;
  }
  return im;
}

int _mean(img.Image im) => im.getPixel(im.width ~/ 2, im.height ~/ 2).r.toInt();

void main() {
  test('lighten gets brighter as the strength grows', () {
    final lo = ImageOps.applyFilter(_grey(100), PageFilter.lighten, 10);
    final hi = ImageOps.applyFilter(_grey(100), PageFilter.lighten, 100);
    expect(_mean(hi), greaterThan(_mean(lo)));
    expect(_mean(hi), greaterThan(100 + 40));
  });

  test('amount 0 leaves lighten almost unchanged', () {
    final out = ImageOps.applyFilter(_grey(120), PageFilter.lighten, 0);
    expect((_mean(out) - 120).abs(), lessThan(3));
  });

  test('black and white gives grey pixels', () {
    final im = img.Image(width: 8, height: 8);
    for (final p in im) {
      p
        ..r = 200
        ..g = 90
        ..b = 40
        ..a = 255;
    }
    final out = ImageOps.applyFilter(im, PageFilter.blackAndWhite, 60);
    final px = out.getPixel(4, 4);
    expect(px.r, px.g);
    expect(px.g, px.b);
  });

  test('settings remember a strength per filter', () {
    const s = AppSettings();
    expect(s.amountFor(PageFilter.enhance), defaultFilterAmount);
    final s2 = s.copyWith(filterAmounts: {PageFilter.enhance: 80});
    expect(s2.amountFor(PageFilter.enhance), 80);
    expect(s2.amountFor(PageFilter.lighten), defaultFilterAmount);
  });
}
