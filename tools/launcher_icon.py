#!/usr/bin/env python3
"""Makes the launcher icon at each size the supported watches ask for.

The icon is a purple figure sitting on a stool, on a transparent background
like the watch's own activity icons. Its source is art/launcher_icon.png, a
large transparent PNG cropped to the figure.

    python3 tools/launcher_icon.py

writes resources/drawables/launcher_icon.png (54 px) and
resources-launcher/<size>/drawables/launcher_icon.png for every size in
SIZES. monkey.jungle points each device at the folder matching the
launcherIcon size in its device profile (compiler.json); a mismatch makes
the compiler rescale the icon and warn. resources/drawables holds the 54 px
icon for the devices that are not listed there.

    python3 tools/launcher_icon.py --from drawing.jpg

first remakes art/launcher_icon.png from a drawing in one colour on white:
the white becomes transparent, edges keep their anti-aliasing, and the
result is cropped to the figure. Then it writes the sizes as above.

Needs Pillow (pip install pillow).
"""
import argparse
import os

from PIL import Image

SIZES = [38, 56, 60, 61, 65, 70]
DEFAULT_SIZE = 54
FILL = 0.96   # figure height as a fraction of the icon
MASTER = 1024  # size of art/launcher_icon.png

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
ART = os.path.join(ROOT, 'art', 'launcher_icon.png')


def cut_out(path):
    """A one-colour drawing on white, as a transparent square RGBA image."""
    im = Image.open(path).convert('RGB')
    # The ink: median of the clearly coloured pixels, by green, the channel
    # that differs most between the purple and white.
    pixels = [p for p in im.resize((256, 256)).getdata() if p[1] < 90]
    if not pixels:
        raise SystemExit('no coloured pixels found in ' + path)
    pixels.sort(key=lambda p: p[1])
    ink = pixels[len(pixels) // 2]
    span = 255 - ink[1]
    # Each pixel is a mix of ink and white; its alpha is the ink's share.
    # Near-0 and near-1 shares are JPEG noise and snap to the end.
    alpha = im.getchannel('G').point(
        lambda v: max(0, min(255, round((255 - v) * 255 / span))))
    alpha = alpha.point(lambda a: 0 if a < 12 else (255 if a > 243 else a))
    out = Image.new('RGBA', im.size, ink + (0,))
    out.putalpha(alpha)
    out = out.crop(alpha.getbbox())
    w, h = out.size
    side = max(w, h)
    square = Image.new('RGBA', (side, side), ink + (0,))
    square.paste(out, ((side - w) // 2, (side - h) // 2))
    return square.resize((MASTER, MASTER), Image.LANCZOS)


def render(art, size):
    """The icon at size x size, the figure centred at FILL of the height."""
    fig = art.crop(art.getchannel('A').getbbox())
    w, h = fig.size
    fh = max(1, round(size * FILL))
    fw = max(1, round(w * fh / h))
    fig = fig.resize((fw, fh), Image.LANCZOS)
    # Transparent pixels carry the ink colour, so nothing darker bleeds
    # into the edges if the icon is scaled again.
    ink = art.getpixel(max(((x, y) for x in range(0, art.width, 16) for y in range(0, art.height, 16)),
                           key=lambda xy: art.getpixel(xy)[3]))[:3]
    icon = Image.new('RGBA', (size, size), ink + (0,))
    icon.paste(fig, ((size - fw) // 2, (size - fh) // 2))
    return icon


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--from', dest='source',
                        help='remake art/launcher_icon.png from this drawing on white')
    args = parser.parse_args()
    if args.source:
        os.makedirs(os.path.dirname(ART), exist_ok=True)
        cut_out(args.source).save(ART, optimize=True)
        print('wrote', os.path.relpath(ART, ROOT))
    art = Image.open(ART).convert('RGBA')
    targets = [(DEFAULT_SIZE, os.path.join(ROOT, 'resources', 'drawables'))]
    targets += [(s, os.path.join(ROOT, 'resources-launcher', str(s), 'drawables')) for s in SIZES]
    for size, folder in targets:
        os.makedirs(folder, exist_ok=True)
        path = os.path.join(folder, 'launcher_icon.png')
        render(art, size).save(path, optimize=True)
        print('wrote', os.path.relpath(path, ROOT))


if __name__ == '__main__':
    main()
