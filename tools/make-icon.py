"""Draws the logo: { -> } on a colored tile. The two converters share it and differ in color.
python tools/make-icon.py out.ico orange|blue   (needs Pillow)"""
import sys
from PIL import Image, ImageDraw

colors = {"orange": ((255, 149, 61), (233, 62, 48)), "blue": ((64, 156, 255), (28, 72, 190))}


def draw(size, top, bottom):
    n = 8 if size < 64 else 4          # drawn larger, then made smaller for smooth edges
    s = size * n
    tile = Image.new("RGBA", (s, s))
    d = ImageDraw.Draw(tile)
    for y in range(s):
        d.line([(0, y), (s, y)], fill=tuple(round(a + (b - a) * y / s) for a, b in zip(top, bottom)) + (255,))
    mask = Image.new("L", (s, s))
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, s - 1, s - 1], s * 0.22, fill=255)
    tile.putalpha(mask)
    white = (255, 255, 255, 255)

    def path(points, width):
        w = width * s
        p = [(x * s, y * s) for x, y in points]
        d.line(p, fill=white, width=round(w), joint="curve")
        for x, y in p:
            d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=white)

    def curve(a, b, c, steps=24):
        return [tuple((1 - t) ** 2 * a[i] + 2 * (1 - t) * t * b[i] + t * t * c[i] for i in (0, 1)) for t in (k / steps for k in range(steps + 1))]

    if size >= 32:
        w = 0.07 if size >= 48 else 0.085
        half = curve((0.29, 0.22), (0.20, 0.22), (0.20, 0.31)) + curve((0.20, 0.41), (0.20, 0.50), (0.12, 0.50))
        left = half + [(x, 1 - y) for x, y in reversed(half)]
        path(left, w)
        path([(1 - x, y) for x, y in left], w)
        path([(0.34, 0.50), (0.65, 0.50)], w * 1.15)
        path([(0.53, 0.37), (0.66, 0.50), (0.53, 0.63)], w * 1.15)
    else:                              # too small for the braces
        path([(0.20, 0.50), (0.78, 0.50)], 0.14)
        path([(0.54, 0.25), (0.79, 0.50), (0.54, 0.75)], 0.14)
    return tile.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    sizes = [256, 128, 64, 48, 32, 24, 20, 16]
    images = [draw(x, *colors[sys.argv[2]]) for x in sizes]
    images[0].save(sys.argv[1], format="ICO", sizes=[(x, x) for x in sizes], append_images=images[1:], bitmap_format="bmp")
