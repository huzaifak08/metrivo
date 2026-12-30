"""Generates the Metrivo launch-screen logo (white "M" + cyan ruler) for Android.

Writes android/app/src/main/res/drawable-<dpi>/splash_icon.png. The image is a
288dp square with the glyph inside the central 192dp circle, which is what the
Android 12+ splash screen API shows; older Android versions draw the same
image centred by launch_background.xml.

Run from the project root: python3 tool/make_splash.py
"""
from pathlib import Path

from PIL import Image

from make_icon_glyph import glyph_image

RES = Path("android/app/src/main/res")
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
CANVAS_DP = 288
GLYPH_DP = 120  # glyph box; its corners stay inside the 192dp circle


def main() -> None:
    glyph = glyph_image().crop(glyph_image().getbbox())
    for name, scale in DENSITIES.items():
        size = round(CANVAS_DP * scale)
        box = round(GLYPH_DP * scale)
        g = glyph.copy()
        g.thumbnail((box, box), Image.LANCZOS)
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        canvas.paste(g, ((size - g.width) // 2, (size - g.height) // 2), g)
        out = RES / f"drawable-{name}" / "splash_icon.png"
        canvas.save(out, optimize=True)
        print(out, canvas.size)


if __name__ == "__main__":
    main()
