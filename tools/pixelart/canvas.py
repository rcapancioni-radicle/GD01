"""Tiny indexed canvas for composing hand-drawn parts into sprite frames.

A pixel is either None (transparent), a (family, level) pair resolved later with a
character palette, or a literal "#RRGGBB[AA]" color. Parts are text grids whose
letters map to (family, level) through LETTERS; '.' is transparent.
"""
import math
import os
import subprocess
import tempfile

# Letter -> (family, level). Levels go from dark (0) to highlight (3).
LETTERS = {
    "s": ("skin", 0), "S": ("skin", 1), "l": ("skin", 2), "L": ("skin", 3),
    "e": ("feature", 0), "o": ("eye", 0), "m": ("lips", 0),
    "h": ("hair", 0), "H": ("hair", 1), "i": ("hair", 2), "I": ("hair", 3),
    "J": ("coat", 0), "j": ("coat", 1), "u": ("coat", 2), "v": ("coat", 3),
    "W": ("shirt", 0), "w": ("shirt", 1), "x": ("shirt", 2),
    "T": ("tie", 0), "t": ("tie", 1),
    "P": ("pants", 0), "p": ("pants", 1), "q": ("pants", 2),
    "b": ("shoes", 0), "B": ("shoes", 1), "n": ("shoes", 2),
    "r": ("accent", 0), "R": ("accent", 1),
    "g": ("glass", 0), "G": ("glass", 1),
    "c": ("prop", 0), "C": ("prop", 1), "k": ("prop", 2), "K": ("prop", 3),
    "y": ("gold", 0), "Y": ("gold", 1),
    "d": ("paper", 0), "D": ("paper", 1), "f": ("paper", 2),
    "z": ("ink", 0),
    "a": ("beard", 0), "A": ("beard", 1), "Z": ("beard", 2),
}

INK = "#0A0C12"
LIGHT_DIR = (0.8, -0.6)   # light comes from the upper right (the facing side)


def grid(text):
    rows = [r for r in text.strip("\n").split("\n")]
    return [r.rstrip() for r in rows]


class Canvas:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.px = [[None] * w for _ in range(h)]

    def put(self, x, y, value):
        if 0 <= x < self.w and 0 <= y < self.h and value is not None:
            self.px[y][x] = value

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.px[y][x]
        return None

    def stamp(self, text, x0, y0, shift=0, flip=False, remap=None):
        """Draws a text grid at (x0, y0). `shift` darkens every level (back limbs),
        `remap` maps family -> family (e.g. a sleeve drawn with the shirt color)."""
        rows = grid(text) if isinstance(text, str) else text
        width = max(len(r) for r in rows)
        for dy, row in enumerate(rows):
            for dx, ch in enumerate(row):
                if ch == "." or ch == " ":
                    continue
                v = LETTERS.get(ch)
                if v is None:
                    raise ValueError("unknown part letter %r" % ch)
                fam, lvl = v
                if remap and fam in remap:
                    fam = remap[fam]
                x = x0 + (width - 1 - dx if flip else dx)
                self.put(x, y0 + dy, (fam, max(0, lvl - shift)))

    def limb(self, a, b, r, family, shift=0, top=2, clip=None):
        """A rounded segment from a to b (radius r), shaded by its normal: the side
        facing LIGHT_DIR is lighter. `top` is the highest level used."""
        (ax, ay), (bx, by) = a, b
        lx, ly = LIGHT_DIR
        minx, maxx = int(math.floor(min(ax, bx) - r - 1)), int(math.ceil(max(ax, bx) + r + 1))
        miny, maxy = int(math.floor(min(ay, by) - r - 1)), int(math.ceil(max(ay, by) + r + 1))
        dx, dy = bx - ax, by - ay
        seg2 = dx * dx + dy * dy or 1e-9
        for y in range(miny, maxy + 1):
            for x in range(minx, maxx + 1):
                if clip and not clip(x, y):
                    continue
                px, py = x + 0.5, y + 0.5
                t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / seg2))
                cx, cy = ax + t * dx, ay + t * dy
                nx, ny = px - cx, py - cy
                d = math.hypot(nx, ny)
                if d > r:
                    continue
                s = (nx * lx + ny * ly) / r
                lvl = 0 if s < -0.3 else (top if s > 0.5 else 1)
                if top >= 3 and s > 0.5 and d > r * 0.55:
                    lvl = 2
                self.put(x, y, (family, max(0, lvl - shift)))

    def outline(self, color=INK):
        """1px outline around the silhouette (4-neighborhood), inside the canvas."""
        edge = []
        for y in range(self.h):
            for x in range(self.w):
                if self.px[y][x] is None and any(
                        self.get(x + ox, y + oy) is not None for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    edge.append((x, y))
        for x, y in edge:
            self.px[y][x] = color

    def to_rgba(self, palette, tint=None):
        out = bytearray()
        for row in self.px:
            for v in row:
                if v is None:
                    out += b"\0\0\0\0"
                    continue
                color = v if isinstance(v, str) else resolve(palette, *v)
                rgba = hex_rgba(color)
                if tint:
                    t, amount = hex_rgba(tint), 0.28
                    rgba = tuple(int(rgba[i] * (1 - amount) + t[i] * amount) for i in range(3)) + (rgba[3],)
                out += bytes(rgba)
        return out


def resolve(palette, family, level):
    ramp = palette.get(family)
    if ramp is None:
        raise KeyError("palette has no family %r" % family)
    return ramp[min(level, len(ramp) - 1)]


def hex_rgba(color):
    c = color.lstrip("#")
    if len(c) == 6:
        c += "FF"
    return tuple(int(c[i:i + 2], 16) for i in range(0, 8, 2))


def write_png(frames, w, h, out, scale=1):
    """frames: list of RGBA bytearrays (w*h each), appended horizontally."""
    total = bytearray()
    for y in range(h):
        for f in frames:
            total += f[y * w * 4:(y + 1) * w * 4]
    with tempfile.NamedTemporaryFile(suffix=".pam", delete=False) as fh:
        fh.write(("P7\nWIDTH %d\nHEIGHT %d\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n"
                  % (w * len(frames), h)).encode())
        fh.write(total)
        tmp = fh.name
    args = ["magick", tmp]
    if scale != 1:
        args += ["-scale", "%d%%" % (scale * 100)]
    args += ["-strip", "-define", "png:exclude-chunk=date,time", "PNG32:" + out]
    subprocess.run(args, check=True)
    os.unlink(tmp)
