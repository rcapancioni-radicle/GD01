#!/usr/bin/env python3
"""Art-direction sketch (not a game asset): one 384x224 gameplay screen of the game
re-imagined with a steampunk mood. Original drawing: copper and brass machine hall,
the database as a brass boiler, Radicle's red roots through the pipes, the cast
re-dressed (goggles, top hat, punch-card sheets).

Usage: tools/pixelart/mockups/steampunk.py OUT_DIR   ->  steampunk_1x.png, steampunk_3x.png
"""
import math
import os
import random
import sys

from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
W, H = 384, 224
FLOOR = 192
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


P = {k: rgb(v) for k, v in {
    "ink": "#0E0A09", "umber0": "#1A1210", "umber1": "#261A15", "umber2": "#35251C", "umber3": "#4A3324",
    "iron0": "#23292B", "iron1": "#363F41", "iron2": "#56605F", "iron3": "#7E8781",
    "cop0": "#4A2416", "cop1": "#7A3C20", "cop2": "#AD5F30", "cop3": "#DE965A",
    "brass0": "#5A4219", "brass1": "#8E6C28", "brass2": "#C69B3E", "brass3": "#F0D584",
    "verd0": "#24453F", "verd1": "#3D7364", "verd2": "#6BA88C",
    "fog0": "#5C4A3A", "fog1": "#8A6E50", "fog2": "#C39A68", "fog3": "#F2C987", "sun": "#FFE6A8",
    "red0": "#5E120B", "red1": "#AF2318", "red2": "#D8402E", "red3": "#FF8A5C",
    "steam": "#E6DCCB", "paper": "#E9DDBF", "paper_d": "#B9A782",
}.items()}


class Pic:
    def __init__(self):
        self.im = Image.new("RGB", (W, H), P["umber0"])
        self.px = self.im.load()

    def put(self, x, y, c, a=1.0):
        x, y = int(x), int(y)
        if 0 <= x < W and 0 <= y < H:
            if a >= 1.0:
                self.px[x, y] = c
            else:
                b = self.px[x, y]
                self.px[x, y] = tuple(int(b[i] + (c[i] - b[i]) * a) for i in range(3))

    def get(self, x, y):
        return self.px[x, y]

    def rect(self, x0, y0, x1, y1, c):
        for y in range(max(0, y0), min(H, y1 + 1)):
            for x in range(max(0, x0), min(W, x1 + 1)):
                self.px[x, y] = c

    def dither(self, x0, y0, x1, y1, c0, c1, t_of):
        """Two-color ordered dither: t_of(x, y) in 0..1 is the share of c1."""
        for y in range(max(0, y0), min(H, y1 + 1)):
            for x in range(max(0, x0), min(W, x1 + 1)):
                t = t_of(x, y)
                self.px[x, y] = c1 if t * 16 > BAYER[y % 4][x % 4] + 0.5 else c0

    def disc(self, cx, cy, r, c):
        for y in range(int(cy - r), int(cy + r) + 1):
            for x in range(int(cx - r), int(cx + r) + 1):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                    self.put(x, y, c)

    def ring(self, cx, cy, r0, r1, c):
        for y in range(int(cy - r1), int(cy + r1) + 1):
            for x in range(int(cx - r1), int(cx + r1) + 1):
                d = (x - cx) ** 2 + (y - cy) ** 2
                if r0 * r0 <= d <= r1 * r1:
                    self.put(x, y, c)

    def glow(self, cx, cy, r, c, strength):
        for y in range(int(cy - r), int(cy + r) + 1):
            for x in range(int(cx - r), int(cx + r) + 1):
                d = math.hypot(x - cx, y - cy) / r
                if d < 1:
                    a = strength * (1 - d) ** 2
                    if a * 16 > BAYER[y % 4][x % 4] * 0.6:
                        self.put(x, y, c, min(a * 1.6, 0.85))


def ramp(name, t):
    keys = [k for k in P if k.startswith(name) and k[len(name):].isdigit()]
    keys.sort()
    return P[keys[max(0, min(len(keys) - 1, int(t * len(keys))))]]


# --- Back wall: the window, the copper panels, the great gears --------------------

def sky(p):
    # Arched window, x 40..176, y 22..150: smoky amber dusk over a factory skyline.
    x0, x1, y0, y1 = 40, 176, 22, 150
    cx, r = (x0 + x1) / 2, (x1 - x0) / 2

    def inside(x, y):
        return x0 <= x <= x1 and y <= y1 and (y >= y0 + r or (x - cx) ** 2 + (y - (y0 + r)) ** 2 <= r * r)

    tops = [P["fog0"], P["fog1"], P["fog2"], P["fog3"]]
    for y in range(y0 - 2, y1 + 1):
        for x in range(x0, x1 + 1):
            if not inside(x, y):
                continue
            t = (y - y0 + 10) / (y1 - y0) * 3.2
            i = min(int(t), 3)
            frac = t - int(t)
            c0, c1 = tops[i], tops[min(i + 1, 3)]
            p.put(x, y, c1 if frac * 16 > BAYER[y % 4][x % 4] else c0)
    # Hazy sun low on the left, big and soft.
    p.glow(86, 118, 34, P["sun"], 0.9)
    p.disc(86, 118, 9, P["sun"])
    # Far chimneys and a slow dirigible (silhouettes, two depths).
    rnd = random.Random(7)
    x = x0
    while x < x1:
        w = rnd.randint(6, 14)
        h = rnd.randint(8, 26)
        for yy in range(y1 - h, y1 + 1):
            for xx in range(x, min(x + w, x1 + 1)):
                if inside(xx, yy):
                    p.put(xx, yy, P["umber3"])
        if rnd.random() < 0.45:   # a chimney
            cxs = x + w // 2
            for yy in range(y1 - h - rnd.randint(10, 22), y1 - h):
                for xx in (cxs, cxs + 1):
                    if inside(xx, yy):
                        p.put(xx, yy, P["umber3"])
            for k in range(14):   # smoke trail drifting right
                sx, sy = cxs + k * 1.4 + 2, y1 - h - 22 - k * 1.6
                if inside(int(sx), int(sy)):
                    p.disc(sx, sy, 1.5 + k * 0.15, P["fog1"])
        x += w + rnd.randint(0, 4)
    for yy in range(y1 - 6, y1 + 1):
        for xx in range(x0, x1 + 1):
            if inside(xx, yy):
                p.put(xx, yy, P["umber2"])
    # Dirigible: shaded envelope, ribs, fins, a gondola.
    for yy in range(44, 63):
        for xx in range(112, 166):
            e = ((xx - 139) / 26) ** 2 + ((yy - 53) / 8.5) ** 2
            if e <= 1:
                c = P["fog1"] if yy < 49 else P["umber3"] if yy < 58 else P["umber2"]
                if (xx - 112) % 9 == 0 and e < 0.9:
                    c = P["umber2"]
                p.put(xx, yy, c)
    for k in range(7):
        p.rect(110 - k // 2, 47 + k, 114, 47 + k, P["umber2"])
        p.rect(110 - k // 2, 59 - k, 114, 59 - k, P["umber2"])
    p.rect(131, 63, 147, 66, P["umber2"])
    for xx in range(133, 146, 3):
        p.put(xx, 64, P["fog3"])
    p.put(134, 62, P["umber2"]); p.put(144, 62, P["umber2"])
    # Mullions: arch frame and a cross of iron with rivets.
    for y in range(y0 - 3, y1 + 4):
        for x in range(x0 - 4, x1 + 5):
            if not inside(x, y) and (inside(x + 3, y) or inside(x - 3, y) or inside(x, y + 3) or inside(x, y - 3)):
                p.put(x, y, P["iron1"] if (x + y) % 9 else P["brass2"])
    for x in range(x0, x1 + 1):
        for y in (86, 87):
            if inside(x, y):
                p.put(x, y, P["iron1"])
    for y in range(y0 - 4, y1 + 1):
        for x in (int(cx), int(cx) + 1, x0 + 45, x0 + 46, x1 - 45, x1 - 44):
            if inside(x, y) and (x in (int(cx), int(cx) + 1) or y > y0 + r - 30):
                p.put(x, y, P["iron1"])
    p.rect(x0 - 6, y1 + 1, x1 + 6, y1 + 5, P["iron2"])
    p.rect(x0 - 6, y1 + 5, x1 + 6, y1 + 6, P["iron0"])


def wall(p):
    # Riveted panels, kept dark and low-contrast so the cast reads first; the copper
    # edges catch the window light, fading with the distance from it.
    for y in range(0, FLOOR):
        for x in range(W):
            panel_x, panel_y = x % 56, y % 44
            near = max(0.0, 1 - math.hypot(x - 108, y - 90) / 230)
            if panel_x in (0, 1) or panel_y in (0, 1):
                c = P["umber0"]
            elif panel_x == 2 or panel_y == 2:
                c = P["cop1"] if near * 16 > BAYER[y % 4][x % 4] + 2 else P["umber3"]
            else:
                c = P["umber2"] if (0.25 + near * 0.5) * 16 > BAYER[y % 4][x % 4] + 6 else P["umber1"]
                if panel_x in (6, 49) and panel_y in (6, 37):
                    c = P["brass1"]
            p.put(x, y, c)
    rnd = random.Random(3)
    for _ in range(26):
        x, y = rnd.randrange(W), rnd.randrange(10, FLOOR - 20)
        for k in range(rnd.randint(4, 10)):
            if k % 2 == 0:
                p.put(x, y + k, P["verd0"])


def gear(p, cx, cy, r, teeth, angle, dark):
    tones = [P["umber2"], P["umber3"], P["brass0"], P["brass1"]] if dark else [P["brass0"], P["brass1"], P["brass2"], P["brass3"]]
    for y in range(int(cy - r - 5), int(cy + r + 6)):
        for x in range(int(cx - r - 5), int(cx + r + 6)):
            dx, dy = x - cx, y - cy
            d = math.hypot(dx, dy)
            a = math.atan2(dy, dx) - angle
            tooth = (math.cos(a * teeth) > 0.2)
            outer = r + (4 if tooth else 0)
            if d > outer or d < r * 0.22:
                continue
            spoke = any(abs(math.sin(math.atan2(dy, dx) - angle - k * math.pi / 3)) * d < 3 for k in range(3))
            if r * 0.35 < d < r * 0.78 and not spoke:
                continue   # cut-outs between the spokes
            light = (-(dx / max(d, 1)) * 0.6 - (dy / max(d, 1)) * 0.8)   # light from upper left (the window)
            level = 1 + (1 if light > 0.25 else 0) - (1 if light < -0.4 else 0)
            if d > outer - 1.2 or abs(d - r * 0.78) < 0.8 or abs(d - r * 0.35) < 0.8:
                level = 0
            p.put(x, y, tones[max(0, min(3, level + (1 if d < r * 0.3 else 0)))])
    p.disc(cx, cy, 2, P["ink"])


def pipes(p):
    # Ceiling bundle, y 0..18: three copper pipes with brass collars.
    for i, (y, r) in enumerate([(4, 3), (11, 4), (17, 2)]):
        for x in range(W):
            for dy in range(-r, r + 1):
                t = (dy + r) / (2 * r)
                c = ramp("cop", 0.9 - t * 0.9)
                if x % 64 in range(i * 7 + 20, i * 7 + 24):
                    c = ramp("brass", 0.9 - t * 0.9)
                p.put(x, y + dy, c)
    # Vertical pipes down the walls.
    for x0, top, bottom in [(16, 18, FLOOR), (198, 18, 118), (278, 18, 70)]:
        for y in range(top, bottom):
            for dx in range(-3, 4):
                t = (dx + 3) / 6
                c = ramp("cop", 0.95 - t * 0.85)
                if y % 40 in (10, 11, 12):
                    c = ramp("brass", 0.95 - t * 0.85)
                p.put(x0 + dx, y, c)
    # Pressure gauge on the left pipe.
    gauge(p, 16, 64, 7, 0.7)


def gauge(p, cx, cy, r, value):
    p.disc(cx, cy, r + 1, P["ink"])
    p.disc(cx, cy, r, P["brass2"])
    p.disc(cx, cy, r - 1.5, P["paper"])
    for k in range(7):
        a = math.pi * (0.8 + k * 1.4 / 6)
        p.put(cx + math.cos(a) * (r - 2.5), cy + math.sin(a) * (r - 2.5), P["umber2"])
    a = math.pi * (0.8 + value * 1.4)
    for s in range(int(r - 1)):
        p.put(cx + math.cos(a) * s, cy + math.sin(a) * s, P["red1"])
    p.put(cx, cy, P["ink"])


# --- Machines: the database boiler, the platform, the floor ---------------------

def boiler(p):
    # The database as a brass boiler: rings, gauges, a glowing sight glass, the roots.
    x0, x1, y0, y1 = 300, 368, 74, FLOOR
    cx = (x0 + x1) / 2
    half = (x1 - x0) / 2
    for y in range(y0, y1):
        for x in range(x0, x1 + 1):
            t = (x - x0) / (x1 - x0)
            light = math.cos((t - 0.3) * math.pi * 0.95)   # cylinder lit from the window side
            tones = [P["umber1"], P["cop0"], P["cop1"], P["cop2"], P["cop3"]]
            v = max(0.0, min(0.999, light * 0.85 + 0.12))
            k = v * 4
            c = tones[int(k)] if (k - int(k)) * 16 < BAYER[y % 4][x % 4] else tones[min(int(k) + 1, 4)]
            if (y - y0) % 26 in (0, 1, 2):
                c = ramp("brass", max(0.02, min(0.98, light * 0.8)))
                if (y - y0) % 26 == 2:
                    c = P["brass0"]
            p.put(x, y, c)
    # Dome
    for y in range(y0 - 14, y0):
        for x in range(x0, x1 + 1):
            if ((x - cx) / half) ** 2 + ((y - y0) / 14) ** 2 <= 1:
                t = (x - x0) / (x1 - x0)
                light = 1 - abs(t - 0.32) * 2.1
                p.put(x, y, ramp("brass", max(0.02, min(0.98, 0.25 + light * 0.75))))
    p.rect(int(cx) - 3, y0 - 22, int(cx) + 3, y0 - 14, P["iron2"])   # safety valve
    p.rect(int(cx) - 5, y0 - 24, int(cx) + 5, y0 - 22, P["brass2"])
    # Rivets on the bands
    for band in range(y0, y1, 26):
        for x in range(x0 + 3, x1, 6):
            p.put(x, band + 1, P["brass3"])
    # Sight glass: the data, glowing cyan-green.
    for y in range(110, 150):
        for x in range(326, 342):
            p.put(x, y, P["verd1"] if (y + x // 2) % 6 else P["verd2"])
    p.glow(334, 130, 20, P["verd2"], 0.35)
    p.rect(324, 108, 343, 109, P["brass2"]); p.rect(324, 150, 343, 151, P["brass2"])
    for y in range(114, 148, 7):
        p.rect(328, y, 339, y, P["paper"])   # records rising
    gauge(p, 312, 92, 6, 0.35)
    gauge(p, 356, 92, 6, 0.85)
    # Outline
    for y in range(y0 - 14, y1):
        for x in range(x0 - 1, x1 + 2):
            if p.get(x, y) != P["ink"] and (x == x0 - 1 or x == x1 + 1):
                p.put(x, y, P["ink"])


def root(p, x, y, angle, length, width, seed, depth=0):
    """A tapering root that wanders and branches; dark core, lit upper edge."""
    rnd = random.Random(seed)
    for i in range(int(length)):
        f = i / length
        w = max(0.6, width * (1 - f * 0.8))
        angle += rnd.uniform(-0.22, 0.22)
        x += math.cos(angle)
        y += math.sin(angle)
        r = int(math.ceil(w))
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                d = math.hypot(dx, dy)
                if d <= w:
                    c = P["red0"] if d > w - 0.8 else P["red1"]
                    if dy < 0 and dx >= 0 and d > w - 1.6 and w > 1.2:
                        c = P["red2"]
                    p.put(x + dx, y + dy, c)
        if depth < 2 and i > 6 and rnd.random() < 0.06:
            root(p, x, y, angle + rnd.choice([-1, 1]) * rnd.uniform(0.6, 1.1), length * (1 - f) * 0.55,
                 w * 0.6, seed * 7 + i, depth + 1)
    if depth > 0 or width < 2:
        p.glow(x, y, 6, P["red3"], 0.5)
        p.put(x, y, P["red3"])


def vine(p, pts, width, seed, shoots=2):
    """A thick root hugging a surface along `pts`: tapering, gently wobbling,
    dark rim, lit top edge; a few short side shoots end in a glowing tip."""
    rnd = random.Random(seed)
    path = []
    for (xa, ya), (xb, yb) in zip(pts, pts[1:]):
        n = int(max(abs(xb - xa), abs(yb - ya)))
        for i in range(n):
            path.append((xa + (xb - xa) * i / n, ya + (yb - ya) * i / n))
    total = len(path)
    shoot_at = sorted(rnd.sample(range(total // 5, total - 8), shoots)) if total > 30 else []
    horizontal = abs(pts[-1][0] - pts[0][0]) > abs(pts[-1][1] - pts[0][1])
    body = []
    for i, (x, y) in enumerate(path):
        f = i / total
        w = max(1.0, width * (1 - f * 0.7))
        wob = math.sin(i * 0.17 + seed) * 1.1
        body.append((x + (0 if horizontal else wob), y + (wob if horizontal else 0), w))
    for x, y, w in body:   # ink outline first
        p.disc(x, y, w + 1, P["ink"])
    for i, (x, y, w) in enumerate(body):
        r = int(math.ceil(w))
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                d = math.hypot(dx, dy)
                if d > w:
                    continue
                side = dy if horizontal else -dx    # lit side: top (or the window side)
                t = -side / max(w, 1)
                c = P["red0"] if t < -0.35 else P["red1"] if t < 0.3 else P["red2"]
                if t > 0.7 and (i + dx) % 5 == 0:
                    c = P["red3"]
                along = (i + (dx if horizontal else dy)) % 9
                if along == 0 and abs(t) < 0.6 and w > 2:
                    c = P["red0"]      # bark rings
                elif along == 1 and t > 0.2 and w > 2:
                    c = P["red2"]
                p.put(x + dx, y + dy, c)
    for i, (x, y) in enumerate(path):
        if i in shoot_at:
            a = rnd.uniform(-2.6, -0.5)
            sx, sy = x, y
            for k in range(rnd.randint(7, 12)):
                a += rnd.uniform(-0.3, 0.3)
                sx += math.cos(a); sy += math.sin(a)
                p.put(sx, sy, P["red1"]); p.put(sx, sy + 1, P["red0"])
            p.glow(sx, sy, 7, P["red3"], 0.55)
            p.put(sx, sy, P["red3"])
    x, y = path[-1]
    p.glow(x, y, 8, P["red3"], 0.6)
    p.put(x, y, P["red3"])


def roots(p):
    # Radicle's roots: out of the boiler's base, along the floor and up two pipes.
    vine(p, [(304, 188), (250, 189), (210, 188), (172, 189)], 4.5, 1, shoots=2)
    vine(p, [(300, 184), (286, 176), (283, 150), (281, 110), (279, 72)], 3.6, 2, shoots=2)
    vine(p, [(350, 192), (360, 206), (380, 222)], 4.0, 3, shoots=0)
    vine(p, [(22, 190), (20, 160), (19, 128), (18, 98)], 3.0, 4, shoots=1)


def platform(p):
    # Riveted iron girder with a brass handrail, x 132..262, top at y 120.
    x0, x1, y = 132, 262, 120
    p.rect(x0, y, x1, y + 2, P["iron3"])
    p.rect(x0, y + 3, x1, y + 9, P["iron1"])
    for x in range(x0, x1, 8):   # lattice
        for k in range(6):
            p.put(x + k, y + 3 + k, P["iron2"])
            p.put(x + 7 - k, y + 3 + k, P["iron0"])
    p.rect(x0, y + 10, x1, y + 10, P["ink"])
    for x in range(x0 + 2, x1, 6):
        p.put(x, y + 1, P["brass2"])
    for x in range(x0, x1 + 1, 26):   # rail posts
        p.rect(x, y - 13, x + 1, y - 1, P["iron2"])
    p.rect(x0, y - 14, x1, y - 13, P["brass2"])
    p.rect(x0, y - 12, x1, y - 12, P["brass0"])
    # Ladder down to the floor at x 238..248 (includes the platform cell).
    for yy in range(y - 2, FLOOR):
        p.put(238, yy, P["iron3"]); p.put(239, yy, P["iron1"])
        p.put(248, yy, P["iron3"]); p.put(249, yy, P["iron1"])
        if (yy - y) % 7 == 0:
            p.rect(240, yy, 247, yy, P["iron2"])


def floor(p):
    for y in range(FLOOR, H):
        for x in range(W):
            tile_x, tile_y = x % 32, (y - FLOOR) % 16
            if tile_y == 0:
                c = P["iron3"]
            elif tile_x == 0 or tile_y == 15:
                c = P["ink"]
            elif tile_y in (1, 2):
                c = P["iron2"]
            else:
                c = P["iron1"] if (x // 2 + y // 2) % 2 or tile_y > 8 else P["iron2"]
                if 10 < tile_x < 22 and 5 < tile_y < 12 and (x + y) % 2:
                    c = P["iron0"]   # grate
            if tile_y in (3, 12) and tile_x in (3, 28):
                c = P["brass2"]
            p.put(x, y, c)


def steam(p, cx, cy, n, seed):
    rnd = random.Random(seed)
    for k in range(n):
        x = cx + rnd.uniform(-4, 4) + k * 0.6
        y = cy - k * 2.2
        r = 2 + k * 0.45
        for yy in range(int(y - r), int(y + r) + 1):
            for xx in range(int(x - r), int(x + r) + 1):
                d = math.hypot(xx - x, yy - y) / r
                if d < 1 and (1 - d) * 16 * (1 - k / n) > BAYER[yy % 4][xx % 4] * 0.7:
                    p.put(xx, yy, P["steam"], 0.75)


# --- Cast: re-dressed sprites from the game -------------------------------------

def load_frame(sheet, index, size=(32, 48)):
    im = Image.open(os.path.join(ROOT, sheet)).convert("RGBA")
    w, h = size
    return im.crop((index * w, 0, index * w + w, h))


def recolor(frame, mapping):
    """mapping(r, g, b, y) -> new rgb or None (keep)."""
    out = frame.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            new = mapping(r, g, b, y)
            if new:
                px[x, y] = (*new, a)
    return out


def lum(r, g, b):
    return (0.3 * r + 0.59 * g + 0.11 * b) / 255


TWEED = [(44, 30, 24), (74, 52, 38), (110, 80, 54), (150, 114, 76)]
CHARCOAL = [(22, 22, 26), (38, 38, 44), (58, 58, 64), (84, 84, 90)]


def hue_blue(r, g, b):
    return b > r + 8 and b >= g and (b - min(r, g)) > 12


def client(frame):
    # Navy suit -> tweed jacket and charcoal trousers; red tie kept; brass goggles.
    def m(r, g, b, y):
        if hue_blue(r, g, b):
            t = min(0.99, lum(r, g, b) * 3.0)
            ramp4 = TWEED if y < 29 else CHARCOAL
            return ramp4[int(t * 4)]
        return None
    out = recolor(frame, m)
    px = out.load()
    top = next(y for y in range(out.height) if any(px[x, y][3] for x in range(out.width)))
    goggles = [
        "..zzzz.zzzz..",
        ".zyYYz.zyYYz.",
        "zyGgGyzyGgGyz",
        ".zyyyz.zyyyz.",
        "..zzzz.zzzz..",
    ]
    colors = {"z": P["ink"], "y": P["brass1"], "Y": P["brass3"], "G": P["verd2"], "g": (200, 240, 220)}
    for dy, row in enumerate(goggles):
        for dx, ch in enumerate(row):
            if ch in colors:
                px[11 + dx, top + 1 + dy] = (*colors[ch], 255)
    return out


def manager(frame):
    # Grey suit -> black frock coat with a plum sheen; top hat; gold monocle.
    def m(r, g, b, y):
        if y > 14 and abs(r - g) < 14 and abs(g - b) < 14 and lum(r, g, b) < 0.6:
            t = lum(r, g, b)
            return P["ink"] if t < 0.18 else ((38, 26, 34) if t < 0.32 else (64, 44, 56) if t < 0.45 else (96, 70, 82))
        return None
    out = recolor(frame, m)
    px = out.load()
    top = next(y for y in range(out.height) if any(px[x, y][3] for x in range(out.width)))
    canvas = Image.new("RGBA", (32, 56), (0, 0, 0, 0))
    canvas.paste(out, (0, 8))
    px = canvas.load()
    t = top + 8
    hat = [(11, 23, t + 1, t + 2), (13, 21, t - 8, t)]   # brim, crown
    for x0, x1, y0, y1 in hat:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px[x, y] = (*P["ink"], 255) if x in (x0, x1) or y == y0 else ((52, 36, 46, 255) if x < (x0 + x1) // 2 + 2 else (30, 22, 28, 255))
    for x in range(14, 21):
        px[x, t - 2] = (*P["red1"], 255)   # hat band
    for x, y in [(20, 6), (21, 6), (22, 6), (20, 7), (22, 7), (20, 8), (21, 8), (22, 8)]:
        px[x, t + y - 2] = (*P["brass3"], 255)   # monocle
    px[22, t + 9] = (*P["brass2"], 255)
    px[22, t + 10] = (*P["brass2"], 255)
    return canvas


def card(p, x, y):
    # A punch card flying (the "Excel sheet" of this world).
    for yy in range(6):
        for xx in range(10):
            c = P["paper"] if 0 < yy < 5 and 0 < xx < 9 else P["ink"]
            if 0 < yy < 5 and 0 < xx < 9 and (xx * 3 + yy * 5) % 4 == 0:
                c = P["umber2"]
            p.put(x + xx, y + yy, c)
    for k in range(1, 7):   # motion streak
        p.put(x - k * 2, y + 3, P["paper_d"], 0.6 - k * 0.08)


def paste(p, sprite, x, y, flip=False):
    if flip:
        sprite = sprite.transpose(Image.FLIP_LEFT_RIGHT)
    p.im.paste(sprite, (x, y), sprite)


def hud(p):
    # Energy as three brass pressure dials, score on an engraved brass plate.
    for i in range(3):
        cx, cy = 12 + i * 14, 12
        p.disc(cx, cy, 6, P["ink"])
        p.disc(cx, cy, 5, P["brass2"])
        p.disc(cx, cy, 3.5, P["red2"] if i < 2 else P["umber2"])
        p.put(cx - 1, cy - 2, P["red3"] if i < 2 else P["umber3"])
    p.rect(300, 4, 378, 18, P["ink"])
    p.rect(301, 5, 377, 17, P["brass1"])
    p.rect(302, 6, 376, 16, P["brass2"])
    p.rect(302, 6, 376, 6, P["brass3"])
    font = {
        "0": ["111", "101", "101", "101", "111"], "3": ["111", "001", "011", "001", "111"],
        "7": ["111", "001", "010", "010", "010"], "1": ["010", "110", "010", "010", "111"],
        "4": ["101", "101", "111", "001", "001"], "2": ["111", "001", "111", "100", "111"],
    }
    x = 312
    for ch in "037314":
        for yy, row in enumerate(font[ch]):
            for xx, bit in enumerate(row):
                if bit == "1":
                    p.rect(x + xx * 2, 7 + yy * 2, x + xx * 2 + 1, 7 + yy * 2 + 1, P["umber0"])
        x += 9


def vignette(p):
    for y in range(H):
        for x in range(W):
            d = math.hypot((x - W / 2) / (W / 2), (y - H / 2) / (H / 2))
            if d > 0.85 and (d - 0.85) * 40 > BAYER[y % 4][x % 4]:
                c = p.get(x, y)
                p.px[x, y] = tuple(int(v * 0.72) for v in c)


def compose():
    p = Pic()
    wall(p)
    gear(p, 330, 22, 38, 12, 0.2, dark=True)
    gear(p, 248, 52, 26, 10, 0.5, dark=True)
    sky(p)
    pipes(p)
    platform(p)
    floor(p)
    boiler(p)
    roots(p)
    # Light from the window on the floor.
    for y in range(FLOOR, H):
        for x in range(40, 200):
            if 0.35 * 16 > BAYER[y % 4][x % 4] and abs(x - 110 - (y - FLOOR) * 0.8) < 46:
                c = p.get(x, y)
                p.px[x, y] = tuple(min(255, int(v * 1.18 + 10)) for v in c)
    steam(p, 198, 118, 9, 1)
    steam(p, 334, 50, 12, 2)
    steam(p, 16, 30, 7, 3)
    hero = client(load_frame("assets/sprites/player/client.png", 0))
    boss_man = manager(load_frame("assets/sprites/enemies/micromanager.png", 0))
    paste(p, hero, 92, FLOOR - 48)
    paste(p, boss_man, 186, 120 - 56, flip=True)
    card(p, 150, 92)
    card(p, 128, 104)
    # Pickup: a brass cog of budget, floating.
    p.disc(70, 150, 4, P["ink"]); p.disc(70, 150, 3, P["brass2"]); p.put(69, 149, P["brass3"]); p.put(70, 150, P["umber2"])
    hud(p)
    vignette(p)
    return p.im


def main(argv):
    out = argv[1] if len(argv) > 1 else "."
    os.makedirs(out, exist_ok=True)
    im = compose()
    im.save(os.path.join(out, "steampunk_1x.png"))
    im.resize((W * 3, H * 3), Image.NEAREST).save(os.path.join(out, "steampunk_3x.png"))


if __name__ == "__main__":
    main(sys.argv)
