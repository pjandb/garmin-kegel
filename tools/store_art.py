#!/usr/bin/env python3
"""Draws the artwork the Connect IQ Store upload form asks for.

    python3 tools/store_art.py

writes into store/:

    cover.png            500 x 500, the listing's cover image (limit 300 KB)
    hero.png             1440 x 720, the optional mobile hero image (limit 2048 KB)
    device-icon-128.png  128 x 128, the optional icon for the store on the watch

All three are the launcher icon from launcher_icon.py. The cover and the
hero put it on a flat background of the disc's edge colour, so the disc
has no visible rim; the hero continues the vibration arcs outward to fill
the width. The device icon is the plain icon with a transparent corner,
in full colour: the form's reduced-colour variants are not drawn.

Standard library only.
"""
import math
import os
import struct
import zlib

import launcher_icon as icon

SAMPLES = 4  # supersampling per axis

# Hero only: arcs outside the disc, in 54 px icon units like the icon's own.
# radius, half-angle either side of horizontal in degrees, opacity
OUTER_ARCS = [(35.0, 30.0, 0.22), (44.0, 26.0, 0.15), (53.0, 23.0, 0.10), (62.0, 20.0, 0.06), (71.0, 18.0, 0.03)]
OUTER_ARC_WIDTH = 2.4


def sample(x, y, outer_arcs):
    """Opaque colour at a point, in 54 px units from the icon's centre."""
    colour, alpha = icon.sample(x, y)
    if alpha > 0:
        return colour
    colour = icon.EDGE
    r = math.hypot(x, y)
    for radius, half_angle, opacity in outer_arcs:
        if abs(r - radius) <= OUTER_ARC_WIDTH / 2:
            angle = math.degrees(math.atan2(abs(y), abs(x)))
            if angle <= half_angle:
                colour = icon.mix(colour, icon.RING_TOP if x < 0 else icon.RING_BOTTOM, opacity)
    return colour


def render(width, height, icon_px, outer_arcs):
    """RGB rows of a width x height image with the icon icon_px across, centred."""
    scale = 54.0 / icon_px
    n = SAMPLES * SAMPLES
    rows = []
    for py in range(height):
        row = bytearray()
        for px in range(width):
            acc = [0.0, 0.0, 0.0]
            for sy in range(SAMPLES):
                for sx in range(SAMPLES):
                    x = (px + (sx + 0.5) / SAMPLES - width / 2) * scale
                    y = (py + (sy + 0.5) / SAMPLES - height / 2) * scale
                    colour = sample(x, y, outer_arcs)
                    for i in range(3):
                        acc[i] += colour[i]
            row += bytes(int(round(c / n)) for c in acc)
        rows.append(bytes(row))
    return rows


def write_png(path, width, height, rows):
    raw = b''.join(b'\x00' + row for row in rows)
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n')
        f.write(icon.chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0)))
        f.write(icon.chunk(b'IDAT', zlib.compress(raw, 9)))
        f.write(icon.chunk(b'IEND', b''))


def main():
    store = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'store')
    write_png(os.path.join(store, 'cover.png'), 500, 500, render(500, 500, 400, []))
    print('wrote cover')
    write_png(os.path.join(store, 'hero.png'), 1440, 720, render(1440, 720, 480, OUTER_ARCS))
    print('wrote hero')
    icon.write_png(os.path.join(store, 'device-icon-128.png'), 128, icon.render(128))
    print('wrote device icon')


if __name__ == '__main__':
    main()
