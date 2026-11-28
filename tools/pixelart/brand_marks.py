#!/usr/bin/env python3
"""Radicle brand marks for the environments, one per theme (64x32 frames, one sheet).
The wordmark is "RADICLE" in the game font (crisp at 8 px, where the real logo would
blur) with the roots growing from the I, as in the logo; each zone dresses it in its
own material: lobby brass plaque, office poster, archive spray stencil, legacy riveted
copper maker's plate, Radicle backlit glass panel.

Output: assets/sprites/deco/brand_marks.png (frames in THEMES order, see sprites.json).
Usage: tools/pixelart/brand_marks.py [--preview DIR]
"""
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from canvas import hex_rgba, write_png  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
FONT = os.path.join(ROOT, "assets/fonts/PressStart2P-Regular.ttf")
W, H = 64, 32
THEMES = ["lobby", "office", "archive", "legacy", "radicle"]

# Roots under the I of RADICLE (x relative to the I's left column), like the logo.
ROOTS = [
    "......X......",
    "......X......",
    ".....XXX.....",
    "....X.X.X....",
    "..XX..X..XX..",
    ".X...X.X...X.",
    "X...X...X...X",
    "...X.....X...",
]


def wordmark():
    """Set of (x, y) pixels of 'RADICLE' (57x9 at most) plus the roots under the I."""
    out = subprocess.run(["magick", "-background", "none", "-fill", "white", "-font", FONT, "-pointsize", "8",
                          "+antialias", "label:RADICLE", "txt:-"], capture_output=True, text=True, check=True).stdout
    pixels = set()
    for line in out.splitlines()[1:]:
        coords, rest = line.split(":", 1)
        x, y = (int(v) for v in coords.split(","))
        alpha = int(rest.split(")")[0].strip().lstrip("(").split(",")[3])
        if alpha > 32000:
            pixels.add((x, y))
    width = max(x for x, _ in pixels) + 1
    height = max(y for _, y in pixels) + 1
    # The I is the 4th letter (8 px cells): find its stem column.
    i_cols = [x for x in range(24, 32) if sum((x, y) in pixels for y in range(height)) >= 6]
    stem = i_cols[len(i_cols) // 2] if i_cols else 27
    for ry, row in enumerate(ROOTS):
        for rx, ch in enumerate(row):
            if ch == "X":
                pixels.add((stem - 6 + rx, height + ry))
    return pixels, width, height + len(ROOTS)


class Frame:
    def __init__(self):
        self.px = [[(0, 0, 0, 0)] * W for _ in range(H)]

    def put(self, x, y, color):
        if 0 <= x < W and 0 <= y < H:
            self.px[y][x] = hex_rgba(color) if isinstance(color, str) else color

    def rect(self, x0, y0, x1, y1, color):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.put(x, y, color)

    def bytes(self):
        out = bytearray()
        for row in self.px:
            for c in row:
                out += bytes(c)
        return out


def stamp(frame, mark, ox, oy, color, shadow=None, light=None, skip=None):
    pixels, _, _ = mark
    for x, y in sorted(pixels):
        if skip and skip(x, y):
            continue
        if shadow:
            frame.put(ox + x + 1, oy + y + 1, shadow) if (x + 1, y + 1) not in pixels else None
        if light and (x, y - 1) not in pixels:
            frame.put(ox + x, oy + y, light)
        else:
            frame.put(ox + x, oy + y, color)


def plate(frame, x0, y0, x1, y1, edge, face, light, dark):
    frame.rect(x0, y0, x1, y1, edge)
    frame.rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, face)
    frame.rect(x0 + 1, y0 + 1, x1 - 1, y0 + 1, light)
    frame.rect(x0 + 1, y1 - 1, x1 - 1, y1 - 1, dark)
    for cx, cy in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)):   # rounded corners
        frame.put(cx, cy, (0, 0, 0, 0))


def lobby(mark):
    # Brass partner plaque: engraved letters, red roots, four screws.
    f = Frame()
    _, w, h = mark
    plate(f, 0, 6, 63, 31, "#5A4219", "#C69B3E", "#F0D584", "#8E6C28")
    for sx, sy in ((3, 9), (60, 9), (3, 28), (60, 28)):
        f.put(sx, sy, "#6B5020")
    ox, oy = (W - w) // 2, 8
    stamp(f, mark, ox, oy, "#3A2A10", shadow="#F0D584", skip=lambda x, y: y >= 9)
    stamp(f, mark, ox, oy, "#AF2318", skip=lambda x, y: y < 9)
    return f


def office(mark):
    # Framed poster on the partition wall: white paper, red mark, a thin tagline rule.
    f = Frame()
    _, w, h = mark
    plate(f, 1, 2, 62, 31, "#2A2E36", "#F4F4F0", "#FFFFFF", "#C8CCD0")
    ox, oy = (W - w) // 2, 5
    stamp(f, mark, ox, oy, "#AF2318")
    return f


def archive(mark):
    # Spray stencil on the concrete: stencil bridges cut the letters, a couple of drips.
    f = Frame()
    _, w, h = mark
    ox, oy = (W - w) // 2, 6
    spray = (175, 35, 24, 215)
    stamp(f, mark, ox, oy, spray, skip=lambda x, y: y == 4 and y < 9 and x % 8 in (2, 5))
    for dx, length in ((6, 4), (33, 6), (49, 3)):
        for k in range(length):
            f.put(ox + dx, oy + 9 + k, (175, 35, 24, 170 - k * 25))
    return f


def legacy(mark):
    # Maker's plate of the machine hall: riveted copper, embossed brass letters.
    f = Frame()
    _, w, h = mark
    plate(f, 0, 5, 63, 31, "#2A1A10", "#7A3C20", "#AD5F30", "#4A2416")
    for x in range(4, 61, 8):
        f.put(x, 7, "#F0D584")
        f.put(x, 29, "#C69B3E")
    ox, oy = (W - w) // 2, 8
    stamp(f, mark, ox, oy, "#C69B3E", shadow="#2A1A10", light="#F0D584", skip=lambda x, y: y >= 9)
    stamp(f, mark, ox, oy, "#D8402E", shadow="#2A1A10", skip=lambda x, y: y < 9)
    return f


def radicle(mark):
    # Backlit glass panel: white letters, red roots, a cool glow around them.
    f = Frame()
    _, w, h = mark
    plate(f, 0, 4, 63, 31, "#0E121A", "#1C2230", "#2A3448", "#141A26")
    pixels, _, _ = mark
    ox, oy = (W - w) // 2, 7
    for x, y in pixels:   # halo around the letters only
        if y >= 9:
            continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in pixels:
                f.put(ox + x + dx, oy + y + dy, "#3A4E6E")
    stamp(f, mark, ox, oy, "#F4F8FF", skip=lambda x, y: y >= 9)
    stamp(f, mark, ox, oy, "#D8402E", skip=lambda x, y: y < 9)
    return f


def main(argv):
    preview = argv[argv.index("--preview") + 1] if "--preview" in argv else None
    mark = wordmark()
    frames = [globals()[t](mark).bytes() for t in THEMES]
    out = os.path.join(preview, "brand_marks.png") if preview else os.path.join(ROOT, "assets/sprites/deco/brand_marks.png")
    write_png(frames, W, H, out, scale=6 if preview else 1)
    print(out)


if __name__ == "__main__":
    main(sys.argv[1:])
