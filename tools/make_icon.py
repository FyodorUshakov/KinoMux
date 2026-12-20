"""Generates a minimalist KinoMux application icon for Windows and macOS."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
BG = (22, 26, 35, 255)
ACCENT = (76, 154, 255, 255)
FG = (238, 241, 246, 255)


def render_icon(size: int) -> Image.Image:
    scale = 4
    s = size * scale
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    pad = int(s * 0.08)
    radius = int(s * 0.22)
    draw.rounded_rectangle([pad, pad, s - pad, s - pad], radius=radius, fill=BG)

    # Geometric K / mux bars: vertical stem + two clean angled arms
    stem_x0 = int(s * 0.29)
    stem_x1 = int(s * 0.39)
    y_top = int(s * 0.25)
    y_bot = int(s * 0.75)
    draw.rounded_rectangle(
        [stem_x0, y_top, stem_x1, y_bot], radius=int(s * 0.03), fill=FG
    )

    mid_y = int(s * 0.50)
    arm_w = int(s * 0.10)
    # Upper arm (accent)
    draw.polygon(
        [
            (stem_x1 + int(s * 0.02), mid_y),
            (int(s * 0.65), y_top),
            (int(s * 0.65) + arm_w, y_top),
            (stem_x1 + int(s * 0.02) + arm_w, mid_y),
        ],
        fill=ACCENT,
    )
    # Lower arm (light)
    draw.polygon(
        [
            (stem_x1 + int(s * 0.02), mid_y),
            (stem_x1 + int(s * 0.02) + arm_w, mid_y),
            (int(s * 0.65) + arm_w, y_bot),
            (int(s * 0.65), y_bot),
        ],
        fill=FG,
    )

    return img.resize((size, size), Image.Resampling.LANCZOS)


def main() -> None:
    win_res = ROOT / "windows" / "runner" / "resources"
    win_res.mkdir(parents=True, exist_ok=True)
    base = render_icon(256)
    base.save(win_res / "app_icon.png")
    base.save(
        win_res / "app_icon.ico",
        format="ICO",
        sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)],
    )

    mac_set = (
        ROOT
        / "macos"
        / "Runner"
        / "Assets.xcassets"
        / "AppIcon.appiconset"
    )
    if mac_set.exists():
        for sz in (16, 32, 64, 128, 256, 512, 1024):
            render_icon(sz).save(mac_set / f"app_icon_{sz}.png")
    print("Generated KinoMux icons.")


if __name__ == "__main__":
    main()
