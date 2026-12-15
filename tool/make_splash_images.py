"""Builds the native splash images from the app icon.

    py -3 tool/make_splash_images.py

Needs Pillow. Writes, from assets/icon/app_icon.png:

- assets/splash/splash_logo.png: 400x400, the icon with rounded corners
  (radius 112 = 0.28 x 400, like AppLogo), transparent outside.
  flutter_native_splash takes it as 4x, so it is 100 dp: AppLogo(size: 100).
- assets/splash/splash_logo_android12.png: 960x960, transparent, the same
  tile in the middle. Android 12+ shows it as 240 dp with the content in a
  160 dp circle; the 100 dp tile's corners stay inside it.

Then: dart run flutter_native_splash:create (see pubspec.yaml).
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icon" / "app_icon.png"
OUT = ROOT / "assets" / "splash"

TILE = 400
RADIUS = round(TILE * 0.28)  # 112, as AppLogo: size * 0.28
ANDROID12_CANVAS = 960
SUPERSAMPLE = 4  # the mask is drawn 4x larger and scaled down: smooth edges


def rounded_mask(size: int, radius: int) -> Image.Image:
    big = Image.new("L", (size * SUPERSAMPLE, size * SUPERSAMPLE), 0)
    ImageDraw.Draw(big).rounded_rectangle(
        (0, 0, size * SUPERSAMPLE - 1, size * SUPERSAMPLE - 1),
        radius=radius * SUPERSAMPLE,
        fill=255,
    )
    return big.resize((size, size), Image.Resampling.LANCZOS)


def tile() -> Image.Image:
    icon = Image.open(SOURCE).convert("RGBA")
    icon = icon.resize((TILE, TILE), Image.Resampling.LANCZOS)
    # Keeps the icon's own alpha where it has any, then cuts the corners.
    alpha = Image.composite(
        icon.getchannel("A"),
        Image.new("L", (TILE, TILE), 0),
        rounded_mask(TILE, RADIUS),
    )
    icon.putalpha(alpha)
    return icon


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    logo = tile()
    logo.save(OUT / "splash_logo.png", optimize=True)

    canvas = Image.new("RGBA", (ANDROID12_CANVAS, ANDROID12_CANVAS), (0, 0, 0, 0))
    offset = (ANDROID12_CANVAS - TILE) // 2
    canvas.alpha_composite(logo, (offset, offset))
    canvas.save(OUT / "splash_logo_android12.png", optimize=True)

    for name in ("splash_logo.png", "splash_logo_android12.png"):
        with Image.open(OUT / name) as image:
            print(f"{name}: {image.size[0]}x{image.size[1]} {image.mode}")


if __name__ == "__main__":
    main()
