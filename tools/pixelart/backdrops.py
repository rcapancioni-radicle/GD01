#!/usr/bin/env python3
"""Painted parallax backdrops (384x224, seamless horizontally) in late-80s style:
ordered-dither gradients, 3-4 tone volumes, small hand-placed details.

Outputs (paths fixed by src/level/level_base.tscn):
  skyline_far.png    opaque dusk sky, moon, far skyline
  city_mid.png       closer buildings (transparent sky)
  windows_office.png office windows: frames, blinds, reflections (glass is translucent)
  wall_archive.png   basement: concrete blocks, pipes, valves, caged lamps
  wall_radicle.png   Radicle floor: glass panels, racks behind, the red roots
Usage: tools/pixelart/backdrops.py [--preview DIR]
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from canvas import hex_rgba, write_png  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
W, H = 384, 224
RED, RED_LIGHT, RED_DARK = "#AF2318", "#D8402E", "#6E140C"
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


class Img:
    def __init__(self, fill=None):
        c = hex_rgba(fill) if fill else (0, 0, 0, 0)
        self.px = [[c] * W for _ in range(H)]

    def put(self, x, y, color):
        if 0 <= y < H:
            x %= W                                   # seamless: wrap horizontally
            c = hex_rgba(color) if isinstance(color, str) else color
            if c[3] == 255:
                self.px[y][x] = c
            elif c[3]:
                b = self.px[y][x]
                a = c[3] / 255.0
                oa = a + b[3] / 255.0 * (1 - a)
                self.px[y][x] = tuple(int((c[k] * a + b[k] * (b[3] / 255.0) * (1 - a)) / oa) for k in range(3)) + (
                    int(oa * 255),)

    def rect(self, x0, y0, x1, y1, color):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.put(x, y, color)

    def vgradient(self, y0, y1, colors, x0=0, x1=W - 1):
        """Vertical gradient through `colors`, ordered-dithered between steps."""
        n = len(colors) - 1
        for y in range(y0, y1 + 1):
            t = (y - y0) / max(1, y1 - y0) * n
            i = min(int(t), n - 1)
            f = t - i
            for x in range(x0, x1 + 1):
                c = colors[i + 1] if f * 16 > BAYER[y % 4][x % 4] + 0.5 else colors[i]
                self.put(x, y, c)

    def bytes(self):
        out = bytearray()
        for row in self.px:
            for c in row:
                out += bytes(c)
        return out


# --- Sky and far skyline ------------------------------------------------------------
def skyline_far():
    img = Img("#141E3C")
    img.vgradient(0, 223, ["#141E3C", "#1A2A4E", "#223460", "#2C3E6E", "#3A4A7E", "#4A5A86", "#5E5E8C"])
    rnd = random.Random(42)
    for _ in range(70):                               # stars, brighter near the top
        x, y = rnd.randrange(W), int(rnd.random() ** 1.8 * 120)
        img.put(x, y, "#C8D4F0" if rnd.random() < 0.25 else "#7A8AB8")
    for x, y in ((40, 22), (211, 14), (330, 60)):     # a few twinkling crosses
        img.put(x, y, "#FFFFFF")
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            img.put(x + dx, y + dy, "#8A9AC8")
    # Moon with craters and a soft halo.
    mx, my, r = 300, 38, 11
    for y in range(my - r - 6, my + r + 7):
        for x in range(mx - r - 6, mx + r + 7):
            d2 = (x - mx) ** 2 + (y - my) ** 2
            if d2 <= r * r:
                lit = (x - mx) * 0.7 - (y - my) * 0.5
                img.put(x, y, "#F4EED8" if lit > 3 else ("#DCD4BC" if lit > -4 else "#B8B09A"))
            elif d2 <= (r + 6) ** 2 and BAYER[y % 4][x % 4] < 3:
                img.put(x, y, "#5A6A9A")
    for cx, cy, cr in ((296, 34, 2), (304, 43, 3), (292, 42, 1), (306, 33, 1)):
        for y in range(cy - cr, cy + cr + 1):
            for x in range(cx - cr, cx + cr + 1):
                if (x - cx) ** 2 + (y - cy) ** 2 <= cr * cr:
                    img.put(x, y, "#B8B09A")
    # Two rows of far buildings (the back one paler, hazy).
    for layer, (base, side, lit, dim, top_min, top_max, seed) in enumerate((
            ("#2A3866", "#32427A", "#8A94B8", "#34447A", 70, 130, 3),
            ("#1E2A50", "#26345E", "#F2DA8A", "#2E3C68", 100, 170, 11))):
        rnd = random.Random(seed)
        x = 0
        while x < W:
            w = rnd.randrange(18, 40)
            top = rnd.randrange(top_min, top_max)
            img.rect(x, top, x + w - 1, 223, base)
            img.rect(x + w - 3, top, x + w - 1, 223, side)          # lit side facing the moon
            style = rnd.randrange(4)
            if style == 0:                                          # stepped top
                img.rect(x + 3, top - 6, x + w - 4, top - 1, base)
                img.rect(x + w // 2 - 1, top - 16, x + w // 2, top - 7, base)
                img.put(x + w // 2, top - 17, "#FF5A4A")            # aircraft light
            elif style == 1:                                        # antenna mast
                img.rect(x + 4, top - 12, x + 4, top - 1, side)
                img.put(x + 4, top - 13, "#FF5A4A")
            elif style == 2:                                        # slanted crown
                for i in range(6):
                    img.rect(x + i, top - 6 + i, x + w - 1 - i, top - 6 + i, base)
            for wy in range(top + 4, 222, 5):
                for wx in range(x + 2, x + w - 4, 3):
                    r = rnd.random()
                    if r < (0.16 if layer else 0.08):
                        img.put(wx, wy, lit)
                        if layer:
                            img.put(wx, wy + 1, "#C8A860")
                    elif r < 0.45:
                        img.put(wx, wy, dim)
            x += w + rnd.randrange(0, 3)
    img.vgradient(200, 223, ["#00000000", "#4A5A8650"])            # horizon haze
    return img


# --- Mid city (transparent sky) -------------------------------------------------------
def city_mid():
    img = Img()
    rnd = random.Random(7)
    x = 0
    while x < W:
        w = rnd.randrange(44, 76)
        top = rnd.randrange(84, 150)
        body, dark, light, edge = "#2E3C62", "#243052", "#3A4A74", "#4A5C8A"
        img.rect(x, top, x + w - 1, 223, body)
        img.rect(x, top, x + 1, 223, dark)                          # shadow side
        img.rect(x + w - 3, top, x + w - 1, 223, light)             # moonlit side
        img.rect(x, top, x + w - 1, top + 1, edge)                  # roof edge
        # Rooftop: water tank on legs, AC units, or a billboard frame.
        kind = rnd.randrange(3)
        if kind == 0:
            tx = x + rnd.randrange(6, w - 16)
            img.rect(tx, top - 14, tx + 9, top - 5, "#3A3226")
            img.rect(tx + 8, top - 14, tx + 9, top - 5, "#4E4434")
            img.rect(tx - 1, top - 16, tx + 10, top - 15, "#2A241C")
            for lx in (tx + 1, tx + 8):
                img.rect(lx, top - 4, lx, top - 1, "#1E2440")
        elif kind == 1:
            for ax in range(x + 5, x + w - 10, 14):
                img.rect(ax, top - 5, ax + 7, top - 1, "#3A4668")
                img.rect(ax + 1, top - 4, ax + 3, top - 2, "#24304E")
        else:
            bx = x + 6
            img.rect(bx, top - 18, bx + w - 14, top - 7, "#1A2038")
            img.rect(bx + 1, top - 17, bx + w - 15, top - 8, "#AF231880")
            img.rect(bx + 3, top - 14, bx + w - 17, top - 13, "#F2E8D8A0")
            for lx in (bx + 2, bx + w - 16):
                img.rect(lx, top - 6, lx, top - 1, "#1E2440")
        # Floors: rows of windows with frames; some offices lit (warm or cool).
        for fy in range(top + 6, 214, 9):
            img.rect(x + 2, fy + 6, x + w - 4, fy + 6, dark)
            for wx in range(x + 4, x + w - 7, 6):
                r = rnd.random()
                c = "#F2DA8A" if r < 0.18 else ("#9FC8E8" if r < 0.26 else "#1C2644")
                img.rect(wx, fy, wx + 3, fy + 3, c)
                if c != "#1C2644":
                    img.rect(wx, fy + 4, wx + 3, fy + 4, "#C8A86080" if c == "#F2DA8A" else "#6A98C080")
                    img.put(wx, fy, "#FFFFFF80")
        x += w + rnd.randrange(2, 8)
    return img


# --- Office windows (foreground wall with glass) --------------------------------------
def windows_office():
    img = Img()
    wall, wall_d, wall_l = "#3A4458", "#2E3648", "#4A5468"
    # Ceiling band with recessed light panels.
    img.rect(0, 0, W - 1, 23, wall)
    img.rect(0, 0, W - 1, 3, wall_d)
    for lx in range(12, W, 64):
        img.rect(lx, 4, lx + 39, 7, "#DCE8F4")
        img.rect(lx, 8, lx + 39, 8, "#9AAAC0")
        img.rect(lx - 1, 3, lx + 40, 3, "#262C3A")
    img.rect(0, 20, W - 1, 23, wall_l)
    img.rect(0, 23, W - 1, 23, "#262C3A")
    # Glass: translucent with diagonal reflection streaks.
    img.rect(0, 24, W - 1, 175, "#CFE0F01A")
    for i in range(0, W, 64):
        for s in range(3):
            x0 = i + 14 + s * 4
            for y in range(28, 172):
                xx = x0 + (172 - y) // 3
                if i + 6 < xx < i + 62:
                    img.put(xx, y, "#E8F2FA22" if s != 1 else "#E8F2FA14")
    # Blinds half-lowered on some windows.
    for i, drop in zip(range(0, W, 64), (40, 0, 64, 18, 0, 52)):
        for y in range(24, 24 + drop, 3):
            img.rect(i + 6, y, i + 63, y + 1, "#B8C4D2C8")
            img.rect(i + 6, y + 1, i + 63, y + 1, "#8A96A8C8")
        if drop:
            img.rect(i + 6, 24 + drop, i + 63, 25 + drop, "#6E7A8C")
            img.rect(i + 34, 26 + drop, i + 34, 30 + drop, "#C8D0DA")   # pull cord
    # Mullions: shaded steel, with a transom rail.
    for i in range(0, W, 64):
        img.rect(i, 0 + 24, i + 5, 175, "#4A5468")
        img.rect(i, 24, i + 1, 175, "#3A4458")
        img.rect(i + 4, 24, i + 5, 175, "#5E6A80")
    img.rect(0, 120, W - 1, 122, "#4A5468")
    img.rect(0, 120, W - 1, 120, "#5E6A80")
    # Sill and wainscot below the windows.
    img.rect(0, 176, W - 1, 223, wall)
    img.rect(0, 176, W - 1, 178, "#6E7A90")
    img.rect(0, 179, W - 1, 180, "#262C3A")
    for px in range(0, W, 32):
        img.rect(px + 2, 186, px + 29, 216, wall_d)
        img.rect(px + 2, 186, px + 29, 186, "#262C3A")
        img.rect(px + 2, 216, px + 29, 216, wall_l)
        img.rect(px + 29, 187, px + 29, 215, wall_l)
    return img


# --- Archive basement -------------------------------------------------------------
def wall_archive():
    img = Img("#46494B")
    rnd = random.Random(5)
    # Staggered concrete blocks, each with its own tone and speckles.
    tones = ["#424547", "#46494B", "#4A4D50", "#4E5154"]
    for row, by in enumerate(range(0, H, 16)):
        off = 16 if row % 2 else 0
        for bx in range(-off, W, 32):
            tone = tones[rnd.randrange(len(tones))]
            img.rect(bx, by, bx + 30, by + 14, tone)
            img.rect(bx, by, bx + 30, by, "#56595C")
            img.rect(bx + 30, by, bx + 30, by + 14, "#3A3D3F")
            for _ in range(6):
                img.put(bx + rnd.randrange(30), by + rnd.randrange(1, 14), "#3C3F41")
        img.rect(0, by + 15, W - 1, by + 15, "#343638")
    # Water stain streaks under the pipes.
    for sx in (40, 170, 290):
        for y in range(50, 120):
            if BAYER[y % 4][sx % 4] < 8:
                img.put(sx + (y // 20) % 2, y, "#3A3C3E")
    # Two horizontal pipes with flanges and bolts, a valve wheel, a vertical pipe.
    for py, h, c, cl, cd in ((28, 8, "#5E6266", "#7E8288", "#44474B"), (44, 5, "#6A5A48", "#8A7860", "#4A3E32")):
        img.rect(0, py, W - 1, py + h - 1, c)
        img.rect(0, py, W - 1, py, cl)
        img.rect(0, py + h - 1, W - 1, py + h - 1, cd)
        for fx in range(20, W, 48):
            img.rect(fx, py - 1, fx + 3, py + h, cl)
            img.rect(fx + 3, py - 1, fx + 3, py + h, cd)
            img.put(fx + 1, py, "#A0A4AA")
            img.put(fx + 1, py + h - 2, "#A0A4AA")
    vx = 330
    img.rect(vx, 36, vx + 5, 223, "#5E6266")
    img.rect(vx, 36, vx, 223, "#7E8288")
    img.rect(vx + 5, 36, vx + 5, 223, "#44474B")
    cx, cy = 118, 40                                     # valve wheel (red handle)
    for y in range(cy - 6, cy + 7):
        for x in range(cx - 6, cx + 7):
            d2 = (x - cx) ** 2 + (y - cy) ** 2
            if 20 <= d2 <= 36 or (d2 < 20 and (x == cx or y == cy)):
                img.put(x, y, "#A8342A" if (x + y) % 3 else "#D05040")
    # Caged wall lamps with an orange glow.
    for lx in (60, 250):
        for y in range(52, 90):
            for x in range(lx - 20, lx + 24):
                d2 = (x - lx - 2) ** 2 + ((y - 60) * 1.4) ** 2
                if d2 < 400 and BAYER[y % 4][x % 4] < (6 if d2 < 150 else 3):
                    img.put(x, y, "#FF9A3C30")
        img.rect(lx - 1, 54, lx + 5, 61, "#2A2C2E")
        img.rect(lx, 55, lx + 4, 60, "#FFC070")
        img.rect(lx + 1, 56, lx + 3, 59, "#FFE8B0")
        for gx in (lx, lx + 2, lx + 4):
            img.rect(gx, 55, gx, 60, "#3A3C3E")
    # Hazard stripes band near the floor.
    for x in range(W):
        for y in range(206, 214):
            img.put(x, y, "#C8A030" if (x + y) // 4 % 2 else "#2A2A28")
    img.rect(0, 205, W - 1, 205, "#56595C")
    img.rect(0, 214, W - 1, 214, "#343638")
    return img


# --- Radicle floor ---------------------------------------------------------------
def wall_radicle():
    img = Img("#34425E")
    img.vgradient(0, 223, ["#2C3852", "#34425E", "#3A4A68", "#34425E"])
    rnd = random.Random(9)
    # Server racks behind the glass, with blinking LEDs.
    for rx in range(8, W, 48):
        img.rect(rx, 60, rx + 27, 190, "#232C40")
        img.rect(rx, 60, rx + 27, 61, "#3A4660")
        img.rect(rx + 27, 60, rx + 27, 190, "#2C3650")
        for uy in range(64, 188, 6):
            img.rect(rx + 2, uy, rx + 25, uy + 4, "#1A2132")
            img.rect(rx + 2, uy, rx + 25, uy, "#2E3850")
            for lx in range(rx + 4, rx + 24, 4):
                r = rnd.random()
                if r < 0.18:
                    img.put(lx, uy + 2, "#5CE08A")
                elif r < 0.3:
                    img.put(lx, uy + 2, "#38C8E0")
                elif r < 0.33:
                    img.put(lx, uy + 2, "#FF9A3C")
    # Glass panels in front (translucent sheen), steel frames every 96 px.
    img.rect(0, 0, W - 1, 223, "#4A608822")
    for i in range(0, W, 96):
        for y in range(0, 224):
            xx = i + 20 + (224 - y) // 4
            if xx < i + 90:
                img.put(xx, y, "#9FB4D818")
                img.put(xx + 1, y, "#9FB4D810")
        img.rect(i, 0, i + 3, 223, "#40506E")
        img.rect(i, 0, i, 223, "#56688A")
        img.rect(i + 3, 0, i + 3, 223, "#2C3852")
    # The red accent stripe with its glow.
    img.vgradient(140, 149, ["#AF231800", "#AF231840"])
    img.rect(0, 150, W - 1, 151, RED)
    img.rect(0, 150, W - 1, 150, RED_LIGHT)
    img.vgradient(152, 161, ["#AF231840", "#AF231800"])
    # The roots motif (faint, big) descending from the top.
    def root(x0, y0, x1, y1, width):
        steps = max(abs(x1 - x0), abs(y1 - y0))
        for s in range(steps + 1):
            x = x0 + (x1 - x0) * s // max(1, steps)
            y = y0 + (y1 - y0) * s // max(1, steps)
            for k in range(width):
                img.put(x + k, y, "#AF231866" if k else "#D8402E66")
    root(192, 0, 192, 60, 3)
    root(192, 60, 160, 100, 2)
    root(193, 60, 224, 100, 2)
    root(160, 100, 150, 140, 2)
    root(224, 100, 238, 140, 2)
    root(160, 100, 132, 122, 1)
    root(224, 100, 256, 118, 1)
    # Ceiling band and floor skirting.
    img.rect(0, 0, W - 1, 11, "#232C40")
    img.rect(0, 11, W - 1, 11, "#56688A")
    for lx in range(24, W, 48):
        img.rect(lx, 4, lx + 15, 6, "#9FF0FF")
        img.rect(lx, 7, lx + 15, 7, "#38C8E0")
    img.rect(0, 212, W - 1, 223, "#232C40")
    img.rect(0, 212, W - 1, 212, "#38C8E0")
    return img


# --- Warehouse (COMMESSA, logistics) ------------------------------------------------
def wall_warehouse():
    img = Img("#3A4652")
    img.vgradient(0, 223, ["#2E3844", "#3A4652", "#44505C", "#3A4652"])
    rnd = random.Random(21)
    # Skylights high up, with dithered light shafts falling to the floor.
    for sx in (40, 232):
        img.rect(sx, 6, sx + 47, 17, "#9FB4C8")
        img.rect(sx, 6, sx + 47, 7, "#DCE8F4")
        for gx in range(sx, sx + 48, 12):
            img.rect(gx, 6, gx + 1, 17, "#4A5664")
        for y in range(18, 200):
            spread = (y - 18) // 5
            for x in range(sx - spread, sx + 48 + spread):
                if BAYER[y % 4][x % 4] < 2:
                    img.put(x, y, "#DCE8F418")
    # Pallet racks: orange beams, blue uprights, boxes and pallets on each level.
    for rx in range(0, W, 96):
        for ux in (rx + 4, rx + 88):
            img.rect(ux, 40, ux + 3, 223, "#2A5A9A")
            img.rect(ux, 40, ux, 223, "#4A7CC0")
            for hy in range(46, 220, 8):
                img.put(ux + 2, hy, "#1A3A6A")
        for level_y in (70, 120, 170):
            img.rect(rx + 4, level_y, rx + 91, level_y + 3, "#F08A2A")
            img.rect(rx + 4, level_y, rx + 91, level_y, "#FFB060")
            img.rect(rx + 4, level_y + 3, rx + 91, level_y + 3, "#A85A1A")
            bx = rx + 9
            while bx < rx + 84:
                w = rnd.randrange(14, 24)
                h = rnd.randrange(14, 26)
                top = level_y - h - 3
                img.rect(bx, level_y - 3, bx + w, level_y - 1, "#8A6838")      # pallet
                img.rect(bx + 2, level_y - 2, bx + 3, level_y - 2, "#4A3218")
                img.rect(bx + w - 3, level_y - 2, bx + w - 2, level_y - 2, "#4A3218")
                tone = rnd.choice(("#B08A58", "#A07A4A", "#C8A070"))
                img.rect(bx + 1, top, bx + w - 1, level_y - 4, tone)
                img.rect(bx + 1, top, bx + w - 1, top, "#D8C098")
                img.rect(bx + w - 2, top, bx + w - 1, level_y - 4, "#7A5A34")
                img.rect(bx + w // 2, top, bx + w // 2, level_y - 4, "#E0D0B0")     # tape
                if rnd.random() < 0.5:
                    img.rect(bx + 3, top + 4, bx + 8, top + 7, "#E8E8E0")         # label
                bx += w + rnd.randrange(3, 8)
    # Hanging lamps.
    for lx in range(48, W, 96):
        img.rect(lx, 0, lx, 26, "#1E2630")
        img.rect(lx - 6, 26, lx + 6, 29, "#2A323C")
        img.rect(lx - 5, 30, lx + 5, 30, "#FFE8B0")
    # Floor markings band.
    img.rect(0, 212, W - 1, 223, "#2E3844")
    for x in range(0, W, 24):
        img.rect(x, 216, x + 11, 217, "#C8A030")
    return img


OUTPUTS = {
    "skyline_far": skyline_far,
    "city_mid": city_mid,
    "windows_office": windows_office,
    "wall_archive": wall_archive,
    "wall_radicle": wall_radicle,
    "wall_warehouse": wall_warehouse,
}


def main(argv):
    preview = argv[argv.index("--preview") + 1] if "--preview" in argv else None
    for name, fn in OUTPUTS.items():
        out = os.path.join(preview, name + ".png") if preview else os.path.join(ROOT, "assets/backgrounds", name + ".png")
        write_png([fn().bytes()], W, H, out, scale=2 if preview else 1)
        print(out)


if __name__ == "__main__":
    main(sys.argv[1:])
