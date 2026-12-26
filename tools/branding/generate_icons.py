"""Generate Air Monitor launcher icons for the Flutter app.

Writes Android legacy + adaptive (foreground/monochrome) icons, the Windows
.ico, an in-app logo asset and a 1024px master. Pure Pillow, no network.

Usage (from repo root):
    python tools/branding/generate_icons.py apps/air_monitor
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from make_logo import draw_logo  # noqa: E402

DENSITIES = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}
ADAPTIVE_BG = "#0D1A30"


def monochrome(img):
    alpha = img.split()[3]
    white = Image.new("RGBA", img.size, (255, 255, 255, 0))
    white.putalpha(alpha)
    return white


def main(app_dir):
    app = Path(app_dir)
    res = app / "android" / "app" / "src" / "main" / "res"
    repo_root = Path(__file__).resolve().parents[2]

    master = draw_logo(1024)
    design = repo_root / "design" / "logo"
    design.mkdir(parents=True, exist_ok=True)
    master.save(design / "air_monitor_logo_1024.png")

    assets = app / "assets" / "branding"
    assets.mkdir(parents=True, exist_ok=True)
    master.resize((512, 512), Image.LANCZOS).save(assets / "logo_512.png")

    fg_master = draw_logo(432, background=False, padding_frac=0.17)
    for name, scale in DENSITIES.items():
        legacy = master.resize((round(48 * scale),) * 2, Image.LANCZOS)
        mip = res / f"mipmap-{name}"
        mip.mkdir(parents=True, exist_ok=True)
        legacy.save(mip / "ic_launcher.png")

        fg = fg_master.resize((round(108 * scale),) * 2, Image.LANCZOS)
        drawable = res / f"drawable-{name}"
        drawable.mkdir(parents=True, exist_ok=True)
        fg.save(drawable / "ic_launcher_foreground.png")
        monochrome(fg).save(drawable / "ic_launcher_monochrome.png")

    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n'
        '</adaptive-icon>\n',
        encoding="utf-8",
    )
    values = res / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        f'    <color name="ic_launcher_background">{ADAPTIVE_BG}</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )

    ico = app / "windows" / "runner" / "resources" / "app_icon.ico"
    master.save(ico, sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("icons written")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "apps/air_monitor")
