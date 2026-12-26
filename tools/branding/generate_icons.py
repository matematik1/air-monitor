"""Generate Air Monitor icons for the Flutter app.

Writes Android legacy + adaptive icons, the status-bar icon, the Windows
.ico, the in-app logo and a 1024px master. Pure Pillow, no network.

Usage (from repo root):
    python tools/branding/generate_icons.py apps/air_monitor
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from make_logo import draw_background, draw_logo, draw_plane  # noqa: E402

DENSITIES = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}


def main(app_dir):
    app = Path(app_dir)
    res = app / "android" / "app" / "src" / "main" / "res"

    master = draw_logo(1024)
    design = Path(__file__).resolve().parents[2] / "design" / "logo"
    design.mkdir(parents=True, exist_ok=True)
    master.save(design / "air_monitor_logo_1024.png")
    assets = app / "assets" / "branding"
    assets.mkdir(parents=True, exist_ok=True)
    master.resize((512, 512), Image.LANCZOS).save(assets / "logo_512.png")

    # Adaptive layers: 108dp canvas, the plane inside the 66dp safe circle.
    background = draw_background(432)
    foreground = draw_plane(432, centre=(0.5, 0.5), scale=0.25)
    small = draw_plane(384, centre=(0.5, 0.5), scale=0.46)
    for name, scale in DENSITIES.items():
        mip = res / f"mipmap-{name}"
        mip.mkdir(parents=True, exist_ok=True)
        master.resize((round(48 * scale),) * 2, Image.LANCZOS).save(mip / "ic_launcher.png")
        drawable = res / f"drawable-{name}"
        drawable.mkdir(parents=True, exist_ok=True)
        layer = (round(108 * scale),) * 2
        background.resize(layer, Image.LANCZOS).save(drawable / "ic_launcher_background.png")
        foreground.resize(layer, Image.LANCZOS).save(drawable / "ic_launcher_foreground.png")
        foreground.resize(layer, Image.LANCZOS).save(drawable / "ic_launcher_monochrome.png")
        small.resize((round(24 * scale),) * 2, Image.LANCZOS).save(drawable / "ic_notification.png")

    (res / "values" / "ic_launcher_background.xml").unlink(missing_ok=True)
    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@drawable/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n'
        '</adaptive-icon>\n', encoding="utf-8")

    master.save(app / "windows" / "runner" / "resources" / "app_icon.ico",
                sizes=[(n, n) for n in (16, 24, 32, 48, 64, 128, 256)])
    print("icons written")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "apps/air_monitor")
