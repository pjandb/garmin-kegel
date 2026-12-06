#!/usr/bin/env python3
"""Makes the artwork the Connect IQ Store upload form asks for.

    python3 tools/store_art.py

reads art/store_hero.jpg, the owner's artwork (the figure on a stool in a
glowing ring, vibration arcs either side, 2912 x 1440), and writes into
store/:

    hero.png             1440 x 720, the optional mobile hero image (limit 2048 KB):
                         the whole artwork, centre-cropped to 2:1
    cover.png            500 x 500, the listing's cover image (limit 300 KB):
                         the ring alone, a square around its centre
    device-icon-128.png  128 x 128, the optional icon for the store on the watch:
                         the same square. The form's reduced-colour variants
                         are not drawn.

The square is RING_CENTRE and RING_SQUARE, in source pixels: the ring is
about 956 px across, and the square leaves a margin round it that stops
short of the outer arcs.

Needs Pillow (pip install pillow).
"""
import os

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
SOURCE = os.path.join(ROOT, 'art', 'store_hero.jpg')
STORE = os.path.join(ROOT, 'store')

RING_CENTRE = (1456, 720)
RING_SQUARE = 1040


def centre_crop(image, aspect):
    """The largest centred crop of image with width / height == aspect."""
    w, h = image.size
    if w / h > aspect:
        cw, ch = round(h * aspect), h
    else:
        cw, ch = w, round(w / aspect)
    left, top = (w - cw) // 2, (h - ch) // 2
    return image.crop((left, top, left + cw, top + ch))


def ring(image):
    cx, cy = RING_CENTRE
    half = RING_SQUARE // 2
    return image.crop((cx - half, cy - half, cx + half, cy + half))


def main():
    art = Image.open(SOURCE).convert('RGB')
    outputs = [
        ('hero.png', centre_crop(art, 2.0).resize((1440, 720), Image.LANCZOS)),
        ('cover.png', ring(art).resize((500, 500), Image.LANCZOS)),
        ('device-icon-128.png', ring(art).resize((128, 128), Image.LANCZOS)),
    ]
    for name, image in outputs:
        path = os.path.join(STORE, name)
        image.save(path, optimize=True)
        print('wrote', os.path.relpath(path, ROOT), os.path.getsize(path) // 1024, 'KB')


if __name__ == '__main__':
    main()
