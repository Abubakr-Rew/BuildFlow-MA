"""Builds the native splash image.

    py -3 tool/make_splash_images.py

Needs Pillow. The native splash is the canvas color only: the logo fades
in on Flutter's SplashScreen, so there is nothing to show before it.
Android 12+ still needs an icon (without one it shows the launcher icon),
so this writes a fully transparent one:

- assets/splash/splash_blank_android12.png: 960x960, transparent (the size
  flutter_native_splash expects for an icon with a background).

Then: dart run flutter_native_splash:create (see pubspec.yaml).
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "splash"
ANDROID12_CANVAS = 960


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    blank = Image.new("RGBA", (ANDROID12_CANVAS, ANDROID12_CANVAS), (0, 0, 0, 0))
    path = OUT / "splash_blank_android12.png"
    blank.save(path, optimize=True)
    print(f"{path.name}: {ANDROID12_CANVAS}x{ANDROID12_CANVAS} transparent")


if __name__ == "__main__":
    main()
