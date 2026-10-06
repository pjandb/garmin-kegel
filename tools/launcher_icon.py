#!/usr/bin/env python3
"""Draws the launcher icon at each size the supported watches ask for.

A dark teal disc, a green-to-blue ring echoing the workout progress ring,
and a white dot with vibration arcs either side. Dimensions are in units
of a 54 px icon, the size the icon was first drawn at.

    python3 tools/launcher_icon.py

writes resources-launcher/<size>/drawables/launcher_icon.png for every
size in SIZES. monkey.jungle points each device at the folder matching the
launcherIcon size in its device profile (compiler.json); a mismatch makes
the compiler rescale the icon and warn. resources/drawables holds the
54 px icon for the devices that are not listed there.

Standard library only.
"""
import math
import os
import struct
import zlib

SIZES = [38, 56, 60, 61, 65, 70]
SAMPLES = 6  # supersampling per axis

EDGE = (0x08, 0x1F, 0x21)
CENTRE = (0x1C, 0x62, 0x66)
RING_TOP = (0x00, 0xDD, 0x77)
RING_BOTTOM = (0x00, 0xAA, 0xFF)
WHITE = (0xFF, 0xFF, 0xFF)

RING_RADIUS = 21.5
RING_WIDTH = 3.6
DOT_RADIUS = 4.0
ARC_WIDTH = 2.4
# radius, half-angle either side of horizontal in degrees, opacity
ARCS = [(9.0, 45.0, 1.0), (14.0, 36.0, 0.6)]


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def sample(x, y):
    """Colour and alpha at a point, in 54 px units from the centre."""
    r = math.hypot(x, y)
    if r > 27.0:
        return (0, 0, 0), 0.0
    u = r / 27.0
    colour = mix(CENTRE, EDGE, 0.53 * u + 0.47 * u * u)
    if abs(r - RING_RADIUS) <= RING_WIDTH / 2:
        t = (y + RING_RADIUS) / (2 * RING_RADIUS)
        colour = mix(RING_TOP, RING_BOTTOM, min(1.0, max(0.0, t)))
    if r <= DOT_RADIUS:
        colour = WHITE
    for radius, half_angle, opacity in ARCS:
        if abs(r - radius) <= ARC_WIDTH / 2:
            angle = math.degrees(math.atan2(abs(y), abs(x)))
            if angle <= half_angle:
                colour = mix(colour, WHITE, opacity)
    return colour, 1.0


def render(size):
    scale = 54.0 / size
    rows = []
    for py in range(size):
        row = bytearray()
        for px in range(size):
            acc = [0.0, 0.0, 0.0]
            alpha = 0.0
            for sy in range(SAMPLES):
                for sx in range(SAMPLES):
                    x = (px + (sx + 0.5) / SAMPLES - size / 2) * scale
                    y = (py + (sy + 0.5) / SAMPLES - size / 2) * scale
                    colour, a = sample(x, y)
                    alpha += a
                    for i in range(3):
                        acc[i] += colour[i] * a
            n = SAMPLES * SAMPLES
            if alpha > 0:
                row += bytes(int(round(c / alpha)) for c in acc)
            else:
                row += bytes(EDGE)
            row.append(int(round(255 * alpha / n)))
        rows.append(bytes(row))
    return rows


def chunk(kind, body):
    return struct.pack('>I', len(body)) + kind + body + struct.pack('>I', zlib.crc32(kind + body))


def write_png(path, size, rows):
    raw = b''.join(b'\x00' + row for row in rows)
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n')
        f.write(chunk(b'IHDR', struct.pack('>IIBBBBB', size, size, 8, 6, 0, 0, 0)))
        f.write(chunk(b'IDAT', zlib.compress(raw, 9)))
        f.write(chunk(b'IEND', b''))


DRAWABLES_XML = """<?xml version="1.0" encoding="UTF-8"?>
<drawables>
    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>
</drawables>
"""


def main():
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'resources-launcher')
    for size in SIZES:
        folder = os.path.join(root, str(size), 'drawables')
        os.makedirs(folder, exist_ok=True)
        write_png(os.path.join(folder, 'launcher_icon.png'), size, render(size))
        with open(os.path.join(folder, 'drawables.xml'), 'w') as f:
            f.write(DRAWABLES_XML)
        print('wrote', size)


if __name__ == '__main__':
    main()
