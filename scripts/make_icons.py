"""Draws the NoteScan app icon and writes every Android size. Run: python scripts/make_icons.py"""
from pathlib import Path
from PIL import Image, ImageDraw

AMBER = (255, 160, 0, 255)
DARK = (31, 19, 0, 255)
PAPER = (255, 255, 255, 255)
RES = Path("android/app/src/main/res")
S = 1024  # drawing size, scaled down for each target


def sheet(draw, scale):
    """The page with a folded corner and text lines; scale 1.0 = whole canvas, <1 = safe zone."""
    c = S / 2
    w, h = 400 * scale, 520 * scale
    l, t, r, b = c - w / 2, c - h / 2, c + w / 2, c + h / 2
    f = 120 * scale
    draw.polygon([(l, t), (r - f, t), (r, t + f), (r, b), (l, b)], fill=PAPER)
    draw.polygon([(r - f, t), (r, t + f), (r - f, t + f)], fill=(255, 224, 163, 255))
    for i, frac in enumerate([0.42, 0.56, 0.70]):
        y = t + h * frac
        draw.rounded_rectangle([l + 60 * scale, y, r - (60 if i < 2 else 150) * scale, y + 26 * scale], 13 * scale, fill=DARK)
    # scan frame corners
    m, ln, wd = 40 * scale, 90 * scale, 22 * scale
    for (x, y, dx, dy) in [(l - m, t - m, 1, 1), (r + m, t - m, -1, 1), (l - m, b + m, 1, -1), (r + m, b + m, -1, -1)]:
        draw.rounded_rectangle([min(x, x + dx * ln), min(y, y + dy * wd), max(x, x + dx * ln), max(y, y + dy * wd)], wd / 2, fill=DARK)
        draw.rounded_rectangle([min(x, x + dx * wd), min(y, y + dy * ln), max(x, x + dx * wd), max(y, y + dy * ln)], wd / 2, fill=DARK)


def legacy():
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, S, S], 230, fill=AMBER)
    sheet(d, 1.0)
    return im


def foreground():
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sheet(ImageDraw.Draw(im), 0.8)  # keeps inside the adaptive-icon safe zone
    return im


def save(im, path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    im.resize((size, size), Image.LANCZOS).save(path)


legacy_img, fg_img = legacy(), foreground()
for name, px, fpx in [("mdpi", 48, 108), ("hdpi", 72, 162), ("xhdpi", 96, 216), ("xxhdpi", 144, 324), ("xxxhdpi", 192, 432)]:
    save(legacy_img, RES / f"mipmap-{name}" / "ic_launcher.png", px)
    save(fg_img, RES / f"mipmap-{name}" / "ic_launcher_foreground.png", fpx)
save(legacy_img, Path("store/play_store_icon_512.png"), 512)

(RES / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)
(RES / "mipmap-anydpi-v26" / "ic_launcher.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@color/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n</adaptive-icon>\n', encoding="utf-8")
(RES / "values" / "ic_launcher_background.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#FFA000</color>\n</resources>\n', encoding="utf-8")
print("icons written")
