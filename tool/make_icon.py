"""Generates Metrivo launcher icon PNGs (full icon + adaptive foreground)."""
import sys
from PIL import Image, ImageDraw

out_dir = sys.argv[1]
S = 2048  # supersampled canvas, downscaled to 1024 for anti-aliasing
k = S / 1024


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def draw_glyph(img):
    d = ImageDraw.Draw(img)
    w = round(100 * k)
    pts = [(300, 640), (300, 280), (512, 508), (724, 280), (724, 640)]
    pts = [(x * k, y * k) for x, y in pts]
    d.line(pts, fill=(255, 255, 255, 255), width=w, joint="curve")
    r = w / 2
    for x, y in (pts[0], pts[-1], pts[1], pts[3], pts[2]):
        d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, 255))
    # Cyan ruler bar with ticks.
    cyan = (34, 211, 238, 255)
    d.rounded_rectangle((250 * k, 760 * k, 774 * k, 808 * k), radius=24 * k, fill=cyan)
    for i, x in enumerate(286 + round(j * 442 / 8) for j in range(9)):
        h = 40 if i % 2 == 0 else 22
        d.rounded_rectangle((x * k, (760 - h) * k, (x + 10) * k, 780 * k),
                            radius=5 * k, fill=cyan)


# Full icon with gradient background.
top, bottom = (124, 108, 240), (60, 40, 180)
bg = Image.new("RGBA", (S, S))
px = ImageDraw.Draw(bg)
for y in range(S):
    px.line([(0, y), (S, y)], fill=lerp(top, bottom, y / (S - 1)) + (255,))
draw_glyph(bg)
bg.resize((1024, 1024), Image.LANCZOS).convert("RGB").save(f"{out_dir}/icon.png")

# Adaptive-icon foreground (transparent), glyph kept inside the safe zone.
fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
draw_glyph(fg)
fg = fg.resize((1024, 1024), Image.LANCZOS)
small = fg.resize((800, 800), Image.LANCZOS)
canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
canvas.paste(small, (112, 112), small)
canvas.save(f"{out_dir}/icon_foreground.png")
print("ok")
