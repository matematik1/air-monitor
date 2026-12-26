"""Air Monitor logo: a plane over radar waves in sky colours.

Pure Pillow, drawn at 4x and downscaled. Usage:
    python make_logo.py <out_dir>
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

SS = 4  # supersampling factor

BG_TOP = (96, 190, 245)      # #60BEF5
BG_BOTTOM = (22, 98, 160)    # #1662A0
# Radar waves: radius (share of the side) and white opacity.
WAVES = ((0.98, 26), (0.74, 34), (0.50, 44), (0.26, 60))
CENTRE = (0.12, 0.88)


def _bezier(points, steps=24):
    out = []
    for i in range(steps + 1):
        t = i / steps
        p = list(points)
        while len(p) > 1:
            p = [((1 - t) * a[0] + t * b[0], (1 - t) * a[1] + t * b[1]) for a, b in zip(p, p[1:])]
        out.append(p[0])
    return out


def _plane():
    """Top view, nose up, unit coordinates; right half mirrored."""
    curves = [
        [(0, -1.0), (.075, -1.0), (.115, -.86), (.12, -.66)],
        [(.12, -.66), (.12, -.45), (.12, -.36), (.17, -.28)],
        [(.17, -.28), (.5, -.02), (.8, .18), (.93, .28)],
        [(.93, .28), (1.0, .34), (1.0, .44), (.93, .44)],
        [(.93, .44), (.6, .34), (.35, .24), (.13, .22)],
        [(.13, .22), (.12, .4), (.10, .52), (.09, .62)],
        [(.09, .62), (.2, .70), (.3, .78), (.36, .84)],
        [(.36, .84), (.40, .89), (.39, .95), (.33, .94)],
        [(.33, .94), (.2, .90), (.1, .88), (0, .88)],
    ]
    half = [p for c in curves for p in _bezier(c)]
    return half + [(-x, y) for x, y in reversed(half)]


def draw_background(size):
    s = size * SS
    column = Image.new("RGB", (1, s))
    for y in range(s):
        t = y / (s - 1)
        column.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(BG_TOP, BG_BOTTOM)))
    img = column.resize((s, s)).convert("RGBA")
    for radius, alpha in WAVES:
        layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        cx, cy = CENTRE
        ImageDraw.Draw(layer).ellipse(
            ((cx - radius) * s, (cy - radius) * s, (cx + radius) * s, (cy + radius) * s),
            fill=(255, 255, 255, alpha))
        img = Image.alpha_composite(img, layer)
    return img.resize((size, size), Image.LANCZOS)


def draw_plane(size, centre=(0.60, 0.40), scale=0.30, angle=45):
    s = size * SS
    img = Image.new("RGBA", (s, s), (255, 255, 255, 0))
    a = math.radians(angle)
    points = [((centre[0] + (x * math.cos(a) - y * math.sin(a)) * scale) * s,
               (centre[1] + (x * math.sin(a) + y * math.cos(a)) * scale) * s) for x, y in _plane()]
    ImageDraw.Draw(img).polygon(points, fill=(255, 255, 255, 255))
    return img.resize((size, size), Image.LANCZOS)


def draw_logo(size, rounded=True):
    img = Image.alpha_composite(draw_background(size), draw_plane(size))
    if rounded:
        s = size * SS
        mask = Image.new("L", (s, s), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, s - 1, s - 1), radius=int(0.225 * s), fill=255)
        img.putalpha(ImageChops.multiply(img.split()[3], mask.resize((size, size), Image.LANCZOS)))
    return img


if __name__ == "__main__":
    out = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    out.mkdir(parents=True, exist_ok=True)
    draw_logo(1024).save(out / "air_monitor_logo_1024.png")
