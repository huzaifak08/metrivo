"""The Metrivo glyph (white "M" + cyan ruler), shared by the splash generator.

Same drawing as draw_glyph() in make_icon.py, on a transparent 1024px canvas.
"""
from PIL import Image, ImageDraw

S = 2048
k = S / 1024


def glyph_image() -> Image.Image:
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    w = round(100 * k)
    pts = [(300, 640), (300, 280), (512, 508), (724, 280), (724, 640)]
    pts = [(x * k, y * k) for x, y in pts]
    d.line(pts, fill=(255, 255, 255, 255), width=w, joint="curve")
    r = w / 2
    for x, y in (pts[0], pts[-1], pts[1], pts[3], pts[2]):
        d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, 255))
    cyan = (34, 211, 238, 255)
    d.rounded_rectangle((250 * k, 760 * k, 774 * k, 808 * k), radius=24 * k, fill=cyan)
    for i, x in enumerate(286 + round(j * 442 / 8) for j in range(9)):
        h = 40 if i % 2 == 0 else 22
        d.rounded_rectangle((x * k, (760 - h) * k, (x + 10) * k, 780 * k),
                            radius=5 * k, fill=cyan)
    return img.resize((1024, 1024), Image.LANCZOS)
