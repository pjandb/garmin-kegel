#!/usr/bin/env python3
"""Draws the artwork the Connect IQ Store upload form asks for.

    python3 tools/store_art.py

writes into store/:

    cover.png            500 x 500, the listing's cover image (limit 300 KB)
    device-icon-128.png  128 x 128, the optional icon for the store on the watch

Both show the launcher icon, the figure on a stool from
art/launcher_icon.png (see launcher_icon.py). The cover puts it on the
black of the watch's AMOLED screen, so the store shows it as the watch
does. The device icon is the figure on a transparent background, in full
colour: the form's reduced-colour variants are not drawn.

store/hero.png (1440 x 720, the optional mobile hero image, limit 2048 KB)
is the owner's own artwork, scaled to size by hand, and this script leaves
it alone.

Needs Pillow (pip install pillow).
"""
import os

from PIL import Image

import launcher_icon as icon

BACKGROUND = (0, 0, 0)

STORE = os.path.join(icon.ROOT, 'store')


def on_background(art, width, height, figure_px):
    """The figure figure_px tall, centred on a width x height background."""
    image = Image.new('RGBA', (width, height), BACKGROUND + (255,))
    figure = icon.render(art, figure_px)
    image.alpha_composite(figure, ((width - figure_px) // 2, (height - figure_px) // 2))
    return image.convert('RGB')


def main():
    art = Image.open(icon.ART).convert('RGBA')
    outputs = [
        ('cover.png', on_background(art, 500, 500, 400)),
        ('device-icon-128.png', icon.render(art, 128)),
    ]
    for name, image in outputs:
        path = os.path.join(STORE, name)
        image.save(path, optimize=True)
        print('wrote', os.path.relpath(path, icon.ROOT), os.path.getsize(path) // 1024, 'KB')


if __name__ == '__main__':
    main()
