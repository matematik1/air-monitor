"""Air Monitor logo: plane over a falling price line with an alert dot.

Drawn with Pillow at 4x supersampling, then downscaled. Usage:
    python make_logo.py <out_dir>
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SS = 4  # supersampling factor
BASE = 1024

BG_TOP = (16, 30, 54)       # #101E36
BG_BOTTOM = (8, 16, 32)     # #081020
LINE_A = (56, 189, 248)     # sky  #38BDF8
LINE_B = (45, 212, 191)     # teal #2DD4BF
PLANE = (241, 245, 249)     # #F1F5F9
ALERT = (251, 191, 36)      # amber #FBBF24


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def gradient(size, top, bottom):
    img = Image.new("RGBA", (size, size))
    px = img.load()
    for y in range(size):
        c = lerp(top, bottom, y / (size - 1)) + (255,)
        for x in range(size):
            px[x, y] = c
    return img


def plane_points(cx, cy, scale, angle_deg):
    # Top view, nose pointing up, unit coordinates.
    half = [
        (0, -1.00), (0.045, -0.985), (0.08, -0.945), (0.105, -0.88), (0.12, -0.78),
        (0.12, -0.20), (0.95, 0.20), (0.95, 0.34), (0.12, 0.13),
        (0.12, 0.62), (0.40, 0.84), (0.40, 0.96), (0.0, 0.86),
    ]
    pts = half + [(-x, y) for (x, y) in reversed(half[1:-1])]
    a = math.radians(angle_deg)
    out = []
    for x, y in pts:
        rx = x * math.cos(a) - y * math.sin(a)
        ry = x * math.sin(a) + y * math.cos(a)
        out.append((cx + rx * scale, cy + ry * scale))
    return out


def draw_logo(size, rounded=True, background=True, padding_frac=0.0):
    s = size * SS
    k = s / BASE

    def P(x, y):
        # padding shrinks artwork towards the centre (adaptive icon safe zone)
        f = 1 - 2 * padding_frac
        return ((BASE / 2 + (x - BASE / 2) * f) * k, (BASE / 2 + (y - BASE / 2) * f) * k)

    f = 1 - 2 * padding_frac
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))

    if background:
        bg = gradient(s, BG_TOP, BG_BOTTOM)
        mask = Image.new("L", (s, s), 0)
        md = ImageDraw.Draw(mask)
        if rounded:
            md.rounded_rectangle((0, 0, s - 1, s - 1), radius=int(0.225 * s), fill=255)
        else:
            md.rectangle((0, 0, s, s), fill=255)
        img.paste(bg, (0, 0), mask)

    # Falling price line (left-high to right-low) with gradient stroke.
    pts = [P(170, 470), P(360, 610), P(500, 540), P(760, 760)]
    width = int(64 * k * f)
    line_layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ld = ImageDraw.Draw(line_layer)
    ld.line(pts, fill=(255, 255, 255, 255), width=width, joint="curve")
    for p in (pts[0],):
        r = width / 2
        ld.ellipse((p[0] - r, p[1] - r, p[0] + r, p[1] + r), fill=(255, 255, 255, 255))
    grad = Image.new("RGBA", (s, s))
    gd = ImageDraw.Draw(grad)
    for x in range(s):
        gd.line([(x, 0), (x, s)], fill=lerp(LINE_A, LINE_B, x / (s - 1)) + (255,))
    img.paste(grad, (0, 0), line_layer.split()[3])

    # Soft glow + alert dot at the low end.
    end = pts[-1]
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gl = ImageDraw.Draw(glow)
    gr = 120 * k * f
    gl.ellipse((end[0] - gr, end[1] - gr, end[0] + gr, end[1] + gr), fill=ALERT + (90,))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=40 * k * f))
    img = Image.alpha_composite(img, glow)
    d = ImageDraw.Draw(img)
    r = 70 * k * f
    d.ellipse((end[0] - r, end[1] - r, end[0] + r, end[1] + r), fill=ALERT + (255,))

    # Plane, flying up-right above the line.
    cx, cy = P(650, 315)
    pts_plane = plane_points(cx, cy, 215 * k * f, 45)
    # Background-coloured halo keeps the plane separated from the line.
    halo = lerp(BG_TOP, BG_BOTTOM, 0.4) + (255,) if background else (0, 0, 0, 0)
    if background:
        d.polygon(pts_plane, fill=halo, outline=halo, width=int(36 * k * f))
    d.polygon(pts_plane, fill=PLANE + (255,))

    return img.resize((size, size), Image.LANCZOS)


def main(out_dir):
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    draw_logo(1024).save(out / "air_monitor_logo_1024.png")
    # Square full-bleed (Android legacy / Windows shapes are masked by OS).
    draw_logo(1024, rounded=False).save(out / "air_monitor_square_1024.png")
    # Adaptive icon layers: 108dp canvas, artwork inside 66dp safe zone.
    draw_logo(432, background=False, padding_frac=0.17).save(out / "ic_foreground_432.png")
    print("ok")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
