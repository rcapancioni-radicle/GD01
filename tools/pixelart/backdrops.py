#!/usr/bin/env python3
"""Painted parallax backdrops (384x224, seamless horizontally) in late-80s style:
ordered-dither gradients, 3-4 tone volumes, small hand-placed details.

Outputs (paths fixed by src/level/level_base.tscn):
  skyline_far.png    opaque dusk sky, moon, far skyline
  city_mid.png       closer buildings (transparent sky)
  windows_office.png open space: windows on top (translucent), light partition wall below
  wall_lobby.png     lobby: high windows, bronze cornice, warm marble wall, sconces
  border_pillar.png  24 px pillar that Level draws where the theme changes
  wall_archive.png   basement archive: ceiling beams and duct, warm concrete, shelving bay, lamp
  wall_radicle.png   Radicle floor: glass panels, racks behind, the red roots
  wall_legacy.png    legacy machine hall (steampunk): riveted panels, arched opening, gears, pipes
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

    def lighten(self, x, y, add):
        """Warm light on an opaque pixel: adds `add` to its RGB (clamped)."""
        if 0 <= y < H:
            x %= W
            c = self.px[y][x]
            self.px[y][x] = tuple(min(255, c[k] + add[k]) for k in range(3)) + (c[3],)

    def crop(self, width):
        """RGBA bytes of the leftmost `width` columns."""
        out = bytearray()
        for row in self.px:
            for c in row[:width]:
                out += bytes(c)
        return out

    def bytes(self):
        out = bytearray()
        for row in self.px:
            for c in row:
                out += bytes(c)
        return out


# --- Radicle's name on the walls ----------------------------------------------------
_MARK = None


def _wordmark():
    global _MARK
    if _MARK is None:
        import brand_marks
        _MARK = brand_marks.wordmark()
    return _MARK


def _shade(c, k):
    """k > 0 lightens, k < 0 darkens (keeps the wall's own texture under the letters)."""
    return tuple(max(0, min(255, int(v + k))) for v in c[:3]) + (c[3],)


def _blend(c, color, a):
    t = hex_rgba(color)
    return tuple(int(c[i] + (t[i] - c[i]) * a) for i in range(3)) + (c[3],)


def wall_name(img, cx, top, letters, roots, scale=2, mode="tint", edge=0, with_roots=True):
    """RADICLE painted big on a backdrop (centered on cx), tone on tone so the actors
    still read first; it repeats with the backdrop, once per screen.
    letters / roots: (color, alpha) to tint toward; edge: a 1 px lit (+) or shadow (-)
    line under each letter stroke (engraved or embossed)."""
    pixels, w, h = _wordmark()
    ox = cx - w * scale // 2
    for (x, y) in pixels:
        is_root = y >= 9
        if is_root and not with_roots:
            continue
        color, alpha = roots if is_root else letters
        for dy in range(scale):
            for dx in range(scale):
                px, py = (ox + x * scale + dx) % W, top + y * scale + dy
                if 0 <= py < H:
                    img.px[py][px] = _blend(img.px[py][px], color, alpha)
        if edge and not is_root and (x, y + 1) not in pixels:
            for dx in range(scale):
                px, py = (ox + x * scale + dx) % W, top + (y + 1) * scale
                if 0 <= py < H:
                    img.px[py][px] = _shade(img.px[py][px], edge)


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


def _city_windows(img, y0, y1, pitch, mullion, mullion_l, mullion_d, blinds=()):
    """Glass band from y0 to y1 (the parallax city shows through), mullions every `pitch`."""
    img.rect(0, y0, W - 1, y1, "#CFE0F01A")
    for i in range(0, W, pitch):
        for s in range(3):
            x0 = i + 12 + s * 4
            for y in range(y0 + 4, y1 - 2):
                xx = x0 + (y1 - y) // 3
                if i + 6 < xx < i + pitch - 2:
                    img.put(xx, y, "#E8F2FA22" if s != 1 else "#E8F2FA14")
    for i, drop in zip(range(0, W, pitch), blinds):
        for y in range(y0, y0 + drop, 3):
            img.rect(i + 6, y, i + pitch - 1, y + 1, "#B8C4D2C8")
            img.rect(i + 6, y + 1, i + pitch - 1, y + 1, "#8A96A8C8")
        if drop:
            img.rect(i + 6, y0 + drop, i + pitch - 1, y0 + drop + 1, "#6E7A8C")
    for i in range(0, W, pitch):
        img.rect(i, y0, i + 5, y1, mullion)
        img.rect(i, y0, i + 1, y1, mullion_d)
        img.rect(i + 4, y0, i + 5, y1, mullion_l)


def _light_cone(img, lx, ly, y_end, add, skip=None, up=False):
    """A lamp's light painted as a lighter tone of the wall, dithered on the edge only."""
    ys = range(ly - 1, y_end, -1) if up else range(ly, y_end)
    for y in ys:
        spread = 6 + abs(y - ly) * 0.5
        for x in range(int(lx - spread), int(lx + spread) + 1):
            if skip and skip(x, y):
                continue
            edge = abs(x - lx) / spread
            if edge < 0.7 or BAYER[y % 4][x % 4] < (1.0 - edge) * 40:
                img.lighten(x, y, add if edge < 0.7 else tuple(v // 2 for v in add))


# --- Office: windows on top, a light interior wall where the actors stand --------------
def windows_office():
    """Open space. Value plan: dark ceiling with light panels, the night city through a
    band of windows, then a light cool partition wall at the actors' height (whiteboard,
    pinboard, clock, a lit vending machine as the accent), dark skirting."""
    img = Img()
    # Ceiling band with recessed light panels.
    img.rect(0, 0, W - 1, 27, "#262C3A")
    for lx in range(12, W, 64):
        img.rect(lx, 18, lx + 39, 21, "#DCE8F4")
        img.rect(lx, 22, lx + 39, 22, "#9AAAC0")
        img.rect(lx - 1, 17, lx + 40, 17, "#1C2230")
    img.rect(0, 25, W - 1, 27, "#3A4458")
    _city_windows(img, 28, 99, 64, "#4A5468", "#5E6A80", "#3A4458", blinds=(30, 0, 48, 12, 0, 36))
    img.rect(0, 100, W - 1, 105, "#5E6A80")                        # transom / sill
    img.rect(0, 100, W - 1, 100, "#8A96AA")
    img.rect(0, 105, W - 1, 105, "#3A4458")
    # Partition wall: light cool panels with soft seams (low internal contrast).
    img.rect(0, 106, W - 1, 197, "#A4ACB8")
    for px in range(0, W, 48):
        img.rect(px, 106, px, 197, "#949CA8")
        img.rect(px + 1, 106, px + 1, 197, "#B0B8C4")
    img.rect(0, 106, W - 1, 108, "#8C94A0")                        # shadow under the sill
    # Whiteboard with a marker chart and a marker tray.
    bx, by = 18, 118
    img.rect(bx, by, bx + 79, by + 43, "#6E7680")
    img.rect(bx + 2, by + 2, bx + 77, by + 41, "#EEF2F6")
    img.rect(bx + 2, by + 2, bx + 77, by + 3, "#FFFFFF")
    for k, h in enumerate((10, 16, 13, 24, 30)):                  # bar chart, rising
        img.rect(bx + 10 + k * 12, by + 36 - h, bx + 16 + k * 12, by + 36, "#4A7CC0" if k < 4 else "#2FA35A")
    for k in range(5):
        img.put(bx + 13 + k * 12, by + 32 - (10, 16, 13, 24, 30)[k], "#E8823A")
    img.rect(bx + 6, by + 37, bx + 72, by + 37, "#3A4250")
    img.rect(bx + 20, by + 44, bx + 59, by + 46, "#8A929C")         # tray
    img.rect(bx + 26, by + 43, bx + 31, by + 43, "#2A5290")
    img.rect(bx + 34, by + 43, bx + 39, by + 43, "#2FA35A")
    # Pinboard with post-its.
    qx, qy = 120, 122
    img.rect(qx, qy, qx + 39, qy + 29, "#7A5A3A")
    img.rect(qx + 2, qy + 2, qx + 37, qy + 27, "#B08A5E")
    for (ox, oy, c) in ((5, 4, "#F2DA6A"), (16, 6, "#8AD0F0"), (27, 3, "#F2DA6A"), (8, 16, "#F0A0B8"),
                        (20, 17, "#9AE08A"), (30, 15, "#F2DA6A")):
        img.rect(qx + ox, qy + oy, qx + ox + 6, qy + oy + 6, c)
        img.rect(qx + ox + 1, qy + oy + 2, qx + ox + 5, qy + oy + 2, "#7A7A7A")
        img.put(qx + ox + 3, qy + oy, "#E8823A")                    # pin
    # Wall clock.
    cx, cy = 190, 128
    for y in range(cy - 8, cy + 9):
        for x in range(cx - 8, cx + 9):
            d2 = (x - cx) ** 2 + (y - cy) ** 2
            if d2 <= 64:
                img.put(x, y, "#2E3440" if d2 > 42 else "#F4F6F8")
    img.rect(cx, cy - 5, cx, cy, "#2E3440")
    img.rect(cx, cy, cx + 3, cy, "#2E3440")
    # Vending machine: the warm accent of the room, with its glow on the wall.
    vx = 296
    _light_cone(img, vx + 18, 196, 140, (14, 10, 4), up=True)
    img.rect(vx, 128, vx + 35, 197, "#3A4250")
    img.rect(vx, 128, vx + 35, 128, "#5A6478")
    img.rect(vx + 35, 128, vx + 35, 197, "#262C3A")
    img.rect(vx + 3, 132, vx + 23, 180, "#FFE0A0")                 # lit front
    for sy in range(136, 178, 9):
        img.rect(vx + 4, sy + 6, vx + 22, sy + 6, "#C89A50")
        for k in range(4):
            img.rect(vx + 5 + k * 5, sy, vx + 7 + k * 5, sy + 5,
                     ("#E8823A", "#2A5290", "#2FA35A", "#E8B830")[(k + sy // 9) % 4])
    img.rect(vx + 26, 136, vx + 32, 150, "#262C3A")                 # keypad
    for ky in range(138, 150, 3):
        img.rect(vx + 27, ky, vx + 31, ky, "#8AD0F0")
    img.rect(vx + 5, 184, vx + 21, 190, "#1C2230")                  # tray
    # Skirting.
    img.rect(0, 198, W - 1, 223, "#2E3648")
    img.rect(0, 198, W - 1, 198, "#6E7A90")
    # Radicle's name as a wall decal on the partition (grey-blue, roots in red).
    wall_name(img, 202, 150, ("#7E8AA0", 0.6), ("#B04A42", 0.6))
    return img


# --- Lobby: clerestory windows over a warm marble wall ----------------------------
def wall_lobby():
    """Company lobby. Value plan: dark coffered ceiling with downlights, high windows
    on the city, a bronze cornice, then a warm light marble wall at the actors' height
    (pilasters, sconces, an abstract artwork, world clocks), dark wood skirting."""
    img = Img()
    rnd = random.Random(11)
    img.rect(0, 0, W - 1, 27, "#221E1A")                            # coffered ceiling
    for cx0 in range(0, W, 48):
        img.rect(cx0 + 4, 4, cx0 + 43, 19, "#2E2924")
        img.rect(cx0 + 4, 4, cx0 + 43, 4, "#3A342D")
        img.rect(cx0 + 22, 20, cx0 + 25, 22, "#FFE8B0")             # downlight
        img.rect(cx0 + 21, 23, cx0 + 26, 23, "#C8A060")
    img.rect(0, 24, W - 1, 27, "#3A342D")
    _city_windows(img, 28, 83, 48, "#6A5434", "#8A7048", "#4A3A24")
    img.rect(0, 84, W - 1, 91, "#7A6040")                           # bronze cornice
    img.rect(0, 84, W - 1, 84, "#B08A58")
    img.rect(0, 88, W - 1, 88, "#5E4A30")
    img.rect(0, 91, W - 1, 91, "#4A3A24")
    # Marble: large slabs, warm and light, faint veins (low internal contrast).
    tones = ["#B4A890", "#B8AC94", "#BCB098", "#B0A48C"]
    for sx in range(0, W, 48):
        for sy in (92, 144):
            img.rect(sx, sy, sx + 47, sy + 51, tones[rnd.randrange(4)])
            img.rect(sx, sy, sx + 46, sy, "#C8BEA8")
            img.rect(sx + 47, sy, sx + 47, sy + 51, "#9C9078")
            x, y = sx + rnd.randrange(4, 40), sy + 2
            while y < sy + 50:                                       # a faint diagonal vein
                if BAYER[y % 4][x % 4] < 10:
                    img.put(x, y, "#ACA088")
                x += rnd.choice((0, 1, 1))
                y += 1
                if not sx < x < sx + 47:
                    break
    # Pilasters (light from the right) at x = 0 (wraps) and x = 192.
    for px in (0, 192):
        x0 = px - 9
        img.rect(x0, 92, x0 + 17, 197, "#C4B8A0")
        img.rect(x0, 92, x0 + 2, 197, "#9C9078")
        img.rect(x0 + 15, 92, x0 + 17, 197, "#D4CAB4")
        img.rect(x0 - 2, 92, x0 + 19, 96, "#8A7048")               # bronze capital
        img.rect(x0 - 2, 92, x0 + 19, 92, "#B08A58")
    # Sconces with warm light up and down the wall.
    for sx in (96, 288):
        _light_cone(img, sx, 112, 94, (20, 14, 4), up=True)
        _light_cone(img, sx, 120, 160, (16, 11, 3))
        img.rect(sx - 4, 112, sx + 4, 119, "#8A7048")
        img.rect(sx - 3, 112, sx + 3, 114, "#FFE8B0")
        img.rect(sx - 4, 119, sx + 4, 119, "#5E4A30")
    # Abstract artwork (left bay) and three world clocks (right bay).
    ax, ay = 26, 128
    img.rect(ax, ay, ax + 51, ay + 35, "#4A3A24")
    img.rect(ax + 2, ay + 2, ax + 49, ay + 33, "#E8E0CC")
    img.rect(ax + 6, ay + 6, ax + 23, ay + 21, "#3E6A8A")
    img.rect(ax + 18, ay + 14, ax + 41, ay + 29, "#D8A040")
    img.rect(ax + 30, ay + 6, ax + 45, ay + 12, "#2E2A26")
    img.rect(ax + 8, ay + 25, ax + 15, ay + 29, "#6A8A5A")
    # Radicle's name engraved in the marble of the right bay (darker letters, lit lower
    # edge), the roots inlaid in a muted red.
    wall_name(img, 292, 132, ("#7E6E54", 0.6), ("#8E3A2A", 0.65), edge=20)
    # Dark wood skirting with a brass line.
    img.rect(0, 198, W - 1, 223, "#3A2A1C")
    img.rect(0, 198, W - 1, 198, "#B08A58")
    img.rect(0, 199, W - 1, 199, "#5E4A30")
    return img


# --- Border pillar between two rooms (24 px wide, drawn by Level on theme borders) ----
PILLAR_W = 24


def border_pillar():
    img = Img()
    x0, x1 = 0, PILLAR_W - 1
    img.rect(x0, 0, x1, 223, "#4A4D52")
    img.rect(x0, 0, x0 + 3, 223, "#323438")                        # shaded left side
    img.rect(x1 - 3, 0, x1, 223, "#666A70")                        # lit right side
    img.rect(x1, 0, x1, 223, "#7A7E84")
    for y in range(0, 224, 32):                                    # plate joints and bolts
        img.rect(x0 + 4, y, x1 - 4, y, "#3A3C40")
        img.put(x0 + 6, y + 3, "#7A7E84")
        img.put(x1 - 6, y + 3, "#7A7E84")
    img.rect(x0, 24, x1, 29, "#5A5E64")                            # capital
    img.rect(x0, 24, x1, 24, "#8A8E94")
    img.rect(x0, 190, x1, 197, "#3E4044")                          # base
    img.rect(x0, 190, x1, 190, "#6A6E74")
    for y in range(176, 190):                                      # hazard band
        for x in range(x0 + 4, x1 - 3):
            img.put(x, y, "#C8A030" if (x + y) // 4 % 2 else "#2A2A28")
    return img


# --- Archive basement -------------------------------------------------------------
def wall_archive():
    """Basement archive. Value plan (Black Tiger style): a dark ceiling band with beams
    and ducts on top, then a warm, light, low-contrast concrete wall where the actors
    stand, so dark suits and their outline read clearly. Two bays split by pillars:
    one with the back rows of archive shelving, one with lamp, fuse box and markings."""
    img = Img("#625A4E")
    rnd = random.Random(5)
    # Concrete blocks: four close tones (low internal contrast), soft mortar.
    tones = ["#6A6255", "#6E6659", "#72695C", "#766D60"]
    for row, by in enumerate(range(32, 200, 16)):
        off = 16 if row % 2 else 0
        for bx in range(-off, W, 32):
            img.rect(bx, by, bx + 31, by + 15, tones[rnd.randrange(len(tones))])
            img.rect(bx, by, bx + 30, by, "#7C7466")                 # lit top edge
            img.rect(bx + 31, by, bx + 31, by + 15, "#5C5448")       # mortar
            for _ in range(5):
                img.put(bx + rnd.randrange(31), by + rnd.randrange(1, 15), "#625A4E")
        img.rect(0, by + 15, W - 1, by + 15, "#5A5246")
    # Damp patch and a long stain down the wall (bay B).
    for cx, cy, r in ((350, 112, 10),):
        for y in range(cy - r, cy + r):
            for x in range(cx - r * 2, cx + r * 2):
                d = ((x - cx) / 2.0) ** 2 + (y - cy) ** 2
                if d < r * r and BAYER[y % 4][x % 4] < (6 if d < r * r * 0.4 else 2):
                    img.put(x, y, "#625A4E")
    for y in range(46, 150):
        if BAYER[y % 4][1] < 9:
            img.put(356 + (y // 24) % 2, y, "#625A4E")

    # Ceiling: dark slab and beams (also the backing of the HUD).
    img.vgradient(0, 21, ["#1E1C19", "#26231F", "#2C2924"])
    for bx in range(0, W, 64):                                       # beam ends
        img.rect(bx, 0, bx + 9, 25, "#34302A")
        img.rect(bx, 0, bx, 25, "#2A2622")
        img.rect(bx + 9, 0, bx + 9, 25, "#433E36")
        img.rect(bx, 25, bx + 9, 25, "#4A443B")
    img.rect(0, 22, W - 1, 23, "#3A362F")
    # Big galvanised duct with seams and rivets, a copper pipe under it.
    img.rect(0, 26, W - 1, 37, "#5E6262")
    img.rect(0, 26, W - 1, 26, "#7A7E7E")
    img.rect(0, 37, W - 1, 37, "#44484A")
    img.rect(0, 38, W - 1, 39, "#4A443B")                            # shadow on the wall
    for sx in range(12, W, 40):
        img.rect(sx, 26, sx + 1, 37, "#6E7272")
        img.put(sx + 3, 28, "#8A8E8E")
        img.put(sx + 3, 35, "#8A8E8E")
    for x in range(W):
        img.put(x, 42, "#8A6A48")
        img.put(x, 43, "#6A5038")
        img.put(x, 44, "#5E584C")
    for fx in range(30, W, 96):                                      # pipe clamps
        img.rect(fx, 40, fx + 2, 45, "#4A4640")

    # Pillars (light from the right): x = 0 (wraps) and x = 192.
    for px in (0, 192):
        x0 = px - 10
        img.rect(x0, 40, x0 + 19, 199, "#787063")
        img.rect(x0, 40, x0 + 3, 199, "#564F44")                     # shaded left side
        img.rect(x0 + 16, 40, x0 + 19, 199, "#8A8272")               # lit right side
        img.rect(x0 - 2, 40, x0 + 21, 44, "#6E6658")                 # capital
        img.rect(x0 - 2, 40, x0 + 21, 40, "#9A9282")
        img.rect(x0 - 2, 190, x0 + 21, 199, "#6A6254")               # base
        img.rect(x0 - 2, 190, x0 + 21, 190, "#8E8676")
        for y in range(60, 186, 30):                                 # chips
            img.put(x0 + 8 + (y // 30) % 3, y, "#6E6658")

    # Bay A: back rows of archive shelving (low contrast, recessed).
    def shelving(x0, x1):
        img.rect(x0, 58, x1, 197, "#4A443B")                         # gap behind
        for sy in (58, 92, 126, 160):
            img.rect(x0, sy + 30, x1, sy + 31, "#6E675B")            # shelf plank
            img.rect(x0, sy + 32, x1, sy + 32, "#4E483F")
            x = x0 + 3
            while x < x1 - 8:
                kind = rnd.randrange(5)
                if kind < 2:                                         # archive box
                    w = 14
                    img.rect(x, sy + 14, x + w - 1, sy + 29, "#74684F")
                    img.rect(x, sy + 14, x + w - 1, sy + 14, "#82755A")
                    img.rect(x + w - 1, sy + 14, x + w - 1, sy + 29, "#5C5140")
                    img.rect(x + 3, sy + 19, x + 9, sy + 22, "#8E866F")  # label
                    img.put(x + 6, sy + 25, "#5C5140")                  # hand hole
                    img.put(x + 7, sy + 25, "#5C5140")
                elif kind < 4:                                       # run of binders
                    n = 3 + rnd.randrange(3)
                    w = n * 3
                    for b in range(n):
                        c = ("#4E5860", "#62503F", "#545C4C", "#666048")[rnd.randrange(4)]
                        top = sy + 8 + rnd.randrange(3)
                        img.rect(x + b * 3, top, x + b * 3 + 2, sy + 29, c)
                        img.put(x + b * 3 + 1, top + 4, "#867E6C")
                        img.rect(x + b * 3 + 2, top, x + b * 3 + 2, sy + 29, "#4E4A42")
                else:                                                # loose papers
                    w = 10
                    for k in range(4):
                        img.rect(x, sy + 26 - k * 2, x + 8, sy + 26 - k * 2, "#8A8270" if k % 2 else "#7A7262")
                x += w + 1 + rnd.randrange(3)
        for ux in range(x0, x1 + 1, 40):                             # uprights
            img.rect(ux, 54, ux + 2, 197, "#4E4A42")
            img.rect(ux + 2, 54, ux + 2, 197, "#6A645A")
            for hy in range(60, 196, 6):
                img.put(ux + 1, hy, "#3E3A34")
        img.rect(x1 - 2, 54, x1, 197, "#4E4A42")

    shelving(22, 170)

    # Bay B: a doorway to the deeper archive under a caged lamp, a fuse box.
    dx0, dx1, dy = 246, 283, 112
    img.vgradient(dy, 197, ["#14120F", "#1C1A16", "#26231E"], dx0, dx1)  # dark corridor
    for k in range(3):                                               # shelves far inside
        sx = dx0 + 6 + k * 11
        img.rect(sx, dy + 30 + k * 4, sx + 6, 197, "#2A2721")
        for sy in range(dy + 36 + k * 4, 196, 12):
            img.rect(sx, sy, sx + 6, sy, "#3A362E")
    img.rect(dx0 - 4, dy - 6, dx1 + 4, dy - 1, "#5A6064")            # metal frame
    img.rect(dx0 - 4, dy - 6, dx1 + 4, dy - 6, "#7A8084")
    img.rect(dx0 - 4, dy - 6, dx0 - 1, 197, "#5A6064")
    img.rect(dx0 - 4, dy - 6, dx0 - 4, 197, "#44484C")
    img.rect(dx1 + 1, dy - 6, dx1 + 4, 197, "#6E7478")
    img.rect(dx1 + 4, dy - 6, dx1 + 4, 197, "#8A9094")
    for x in range(dx0, dx1 + 1):                                    # hazard header
        for y in range(dy - 4, dy - 2):
            img.put(x, y, "#C8A030" if (x + y) // 3 % 2 else "#2A2A28")
    lx = (dx0 + dx1) // 2 - 2
    ly = dy - 22
    for y in range(ly - 6, 198):                                     # warm light cone
        spread = 8 + (y - ly) * 0.5
        for x in range(int(lx + 2 - spread), int(lx + 3 + spread)):
            if dx0 - 4 <= x <= dx1 + 4 and y >= dy - 6:
                continue                                             # not on the doorway
            edge = abs(x - lx - 2) / spread
            if edge < 0.7 or BAYER[y % 4][x % 4] < (1.0 - edge) * 40:
                img.lighten(x, y, (22, 14, 2) if edge < 0.7 else (12, 8, 1))
    img.rect(lx + 1, ly - 6, lx + 3, ly, "#3A3630")                  # bracket
    img.rect(lx - 2, ly, lx + 6, ly + 9, "#2E2B26")
    img.rect(lx - 1, ly + 1, lx + 5, ly + 8, "#FFC070")
    img.rect(lx, ly + 2, lx + 4, ly + 7, "#FFE8B0")
    for gx in (lx - 1, lx + 2, lx + 5):
        img.rect(gx, ly + 1, gx, ly + 8, "#3A3630")
    fx, fy = 210, 100                                                # fuse box
    img.rect(fx, fy, fx + 21, fy + 29, "#5A6064")
    img.rect(fx, fy, fx + 21, fy, "#7A8084")
    img.rect(fx + 21, fy, fx + 21, fy + 29, "#44484C")
    img.rect(fx, fy + 29, fx + 21, fy + 29, "#3A3E42")
    img.rect(fx + 3, fy + 4, fx + 17, fy + 22, "#4E5458")
    img.rect(fx + 7, fy + 9, fx + 13, fy + 15, "#C8A030")            # warning plate
    img.put(fx + 10, fy + 11, "#2A2A28")
    img.put(fx + 10, fy + 12, "#2A2A28")
    img.put(fx + 10, fy + 14, "#2A2A28")
    img.rect(fx + 18, fy + 12, fx + 19, fy + 16, "#8A9094")          # handle
    img.rect(fx + 10, 45, fx + 11, fy - 1, "#5A5E60")                # conduit up to the duct
    img.rect(fx + 11, 45, fx + 11, fy - 1, "#44484A")
    # Stencilled floor marker: "-2" and an arrow pointing right.
    STENCIL = [
        "..........###.......#......",
        ".........#...#......##.....",
        ".............#..#######....",
        "..#####.....#...########...",
        "...........#....#######....",
        "..........#.........##.....",
        ".........#####......#......",
    ]
    for y, row in enumerate(STENCIL):
        for x, ch in enumerate(row):
            if ch == "#":
                img.put(322 + x, 150 + y, "#C8B890")
    img.rect(318, 146, 352, 146, "#C8B89060")
    img.rect(318, 160, 352, 160, "#C8B89060")

    # Skirting: a darker plinth and a worn yellow line on top of it.
    img.rect(0, 198, W - 1, 223, "#4A443B")
    img.rect(0, 198, W - 1, 198, "#C8A030")
    img.rect(0, 199, W - 1, 199, "#8A7028")
    for x in range(0, W, 7):
        img.put(x + (x // 7) % 3, 198, "#7A6630")                    # worn paint
    # Radicle's name sprayed big through a stencil above the door (faded red on concrete).
    wall_name(img, 286, 54, ("#8E3A2E", 0.5), ("#8E3A2E", 0.5))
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
    # Radicle's name as a frosted film on the glass, over the racks (roots in red).
    wall_name(img, 192, 56, ("#C8D4F0", 0.35), ("#D8402E", 0.6))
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
    # Radicle's name stencilled big on the wall band above the racks.
    wall_name(img, 160, 20, ("#8A96A4", 0.45), ("#8A96A4", 0.45), with_roots=False)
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


# --- Legacy machine hall (steampunk zone) -------------------------------------------
def _gear(img, cx, cy, r, teeth, angle, tones):
    """A spoked gear, lit from the upper left; tones dark -> light (4)."""
    import math
    for y in range(int(cy - r - 5), int(cy + r + 6)):
        for x in range(int(cx - r - 5), int(cx + r + 6)):
            dx, dy = x - cx, y - cy
            d = math.hypot(dx, dy)
            a = math.atan2(dy, dx) - angle
            outer = r + (4 if math.cos(a * teeth) > 0.2 else 0)
            if d > outer or d < r * 0.2:
                continue
            spoke = any(abs(math.sin(math.atan2(dy, dx) - angle - k * math.pi / 3)) * d < 3 for k in range(3))
            if r * 0.36 < d < r * 0.76 and not spoke:
                continue
            light = -(dx / max(d, 1)) * 0.6 - (dy / max(d, 1)) * 0.8
            level = 1 + (1 if light > 0.25 else 0) - (1 if light < -0.4 else 0)
            if d > outer - 1.2 or abs(d - r * 0.76) < 0.8 or abs(d - r * 0.36) < 0.8:
                level = 0
            img.put(x, y, tones[max(0, min(3, level))])
    img.rect(int(cx) - 1, int(cy) - 1, int(cx) + 1, int(cy) + 1, tones[0])


def _gauge(img, cx, cy, r, value):
    import math
    for y in range(cy - r - 1, cy + r + 2):
        for x in range(cx - r - 1, cx + r + 2):
            d = math.hypot(x - cx, y - cy)
            if d <= r + 1:
                img.put(x, y, "#1A1410" if d > r else "#C69B3E" if d > r - 1.5 else "#E9DDBF")
    a = math.pi * (0.8 + value * 1.4)
    for k in range(r - 1):
        img.put(round(cx + math.cos(a) * k), round(cy + math.sin(a) * k), "#AF2318")
    img.put(cx, cy, "#1A1410")


def wall_legacy():
    """Legacy machine hall. Same value plan as the other zones: dark ceiling with the
    copper pipe bundle, then a warm mid-light wall of riveted panels behind the actors
    (dark suits read on it); an arched opening on the furnace hall at dusk, a big gear,
    pipes with gauges. The steampunk mood of the zone the client must leave behind."""
    import math
    img = Img("#6A5040")
    rnd = random.Random(9)
    # Riveted panels: close warm tones, lit top/left edge, soft seams, brass rivets.
    tones = ["#6A5040", "#6E5343", "#725746", "#66503F"]
    for row, by in enumerate(range(26, 204, 30)):
        off = 24 if row % 2 else 0
        for bx in range(-off, W, 48):
            img.rect(bx, by, bx + 47, by + 29, tones[rnd.randrange(len(tones))])
            img.rect(bx, by, bx + 46, by, "#86664E")
            img.rect(bx, by, bx, by + 28, "#7E604A")
            img.rect(bx + 47, by, bx + 47, by + 29, "#4E3A2E")
            img.rect(bx, by + 29, bx + 47, by + 29, "#4E3A2E")
            for rx, ry in ((4, 4), (43, 4), (4, 25), (43, 25)):
                img.put(bx + rx, by + ry, "#B08A3A")
                img.put(bx + rx, by + ry + 1, "#4E3A2E")
    for _ in range(22):                                              # verdigris streaks
        x, y = rnd.randrange(W), rnd.randrange(40, 180)
        for k in range(rnd.randint(4, 10)):
            if k % 2 == 0:
                img.put(x, y + k, "#56766A")

    # Arched opening on the furnace hall (x 120..232): dusk glow, chimneys, flywheel.
    x0, x1, y0, y1 = 122, 230, 44, 176
    cx, r = (x0 + x1) / 2, (x1 - x0) / 2

    def inside(x, y):
        return x0 <= x <= x1 and y <= y1 and (y >= y0 + r or (x - cx) ** 2 + (y - (y0 + r)) ** 2 <= r * r)

    sky = ["#5C4A3A", "#8A6E50", "#C39A68", "#F2C987"]
    for y in range(y0 - 2, y1 + 1):
        for x in range(x0, x1 + 1):
            if inside(x, y):
                t = (y - y0 + 6) / (y1 - y0) * 3.0
                i = min(int(t), 3)
                img.put(x, y, sky[min(i + 1, 3)] if (t - int(t)) * 16 > BAYER[y % 4][x % 4] else sky[i])
    for y in range(int(y1 - 70), y1 + 1):                            # furnace glow, low
        for x in range(x0, x1 + 1):
            d = math.hypot((x - 160) / 1.6, y - (y1 - 8))
            if inside(x, y) and d < 46 and (1 - d / 46) * 16 > BAYER[y % 4][x % 4] * 0.7:
                img.put(x, y, "#FFE6A8")
    _gear(img, 204, 120, 30, 10, 0.3, ["#4A3324", "#5C4030", "#6E4E38", "#7E5C42"])   # far flywheel
    x = x0
    while x < x1:                                                    # chimneys, factory line
        w, h = rnd.randint(6, 12), rnd.randint(10, 30)
        for yy in range(y1 - h, y1 + 1):
            for xx in range(x, min(x + w, x1 + 1)):
                if inside(xx, yy):
                    img.put(xx, yy, "#4A3324")
        if rnd.random() < 0.5:
            for yy in range(y1 - h - rnd.randint(10, 24), y1 - h):
                for xx in (x + w // 2, x + w // 2 + 1):
                    if inside(xx, yy):
                        img.put(xx, yy, "#4A3324")
        x += w + rnd.randint(1, 5)
    for yy in range(58, 72):                                         # the dirigible
        for xx in range(134, 178):
            e = ((xx - 156) / 21) ** 2 + ((yy - 65) / 6.5) ** 2
            if e <= 1 and inside(xx, yy):
                img.put(xx, yy, "#8A6E50" if yy < 62 else "#5C4A3A" if yy < 69 else "#4A3324")
    img.rect(150, 72, 162, 74, "#4A3324")
    for y in range(y0 - 4, y1 + 5):                                  # iron frame, brass rivets
        for x in range(x0 - 5, x1 + 6):
            if not inside(x, y) and any(inside(x + ox, y + oy) for ox, oy in ((4, 0), (-4, 0), (0, 4), (0, -4))):
                img.put(x, y, "#B08A3A" if (x + y) % 9 == 0 else "#3A3F40")
    for y in range(y0, y1 + 1):                                      # mullions
        for xx in (int(cx), x0 + 36, x1 - 36):
            if inside(xx, y) and (xx == int(cx) or y > y0 + r - 24):
                img.put(xx, y, "#3A3F40")
    for x in range(x0, x1 + 1):
        if inside(x, 110):
            img.put(x, 110, "#3A3F40")
    img.rect(x0 - 8, y1 + 1, x1 + 8, y1 + 5, "#5A605C")              # sill
    img.rect(x0 - 8, y1 + 1, x1 + 8, y1 + 1, "#7E847E")

    # Big gear on the wall, half in shadow, and a small one meshing.
    _gear(img, 318, 92, 34, 12, 0.15, ["#3E2E24", "#5A4232", "#7A5A40", "#9A7448"])
    _gear(img, 262, 120, 15, 8, 0.4, ["#3E2E24", "#6B5020", "#8E6C28", "#C69B3E"])

    # Radicle's name embossed on the panels under the gear (lighter copper, shadow below),
    # the roots in copper red.
    wall_name(img, 300, 30, ("#B08A68", 0.75), ("#B8482E", 0.7), edge=-24)
    # Vertical pipes with gauges and collars.
    for px in (30, 360):
        for y in range(26, 204):
            for dx in range(-3, 4):
                t = (dx + 3) / 6
                c = ["#DE965A", "#AD5F30", "#7A3C20", "#4A2416"][min(3, int(t * 4))]
                if y % 44 in (10, 11, 12):
                    c = ["#F0D584", "#C69B3E", "#8E6C28", "#5A4219"][min(3, int(t * 4))]
                img.put(px + dx, y, c)
    _gauge(img, 30, 84, 7, 0.65)
    _gauge(img, 360, 140, 6, 0.3)

    # Ceiling: dark slab and the copper pipe bundle (backing of the HUD).
    img.vgradient(0, 25, ["#140F0C", "#1C1511", "#241B16"])
    for i, (yc, rr) in enumerate([(5, 3), (13, 4), (21, 2)]):
        for x in range(W):
            for dy in range(-rr, rr + 1):
                t = (dy + rr) / (2 * rr + 1)
                c = ["#DE965A", "#AD5F30", "#7A3C20", "#4A2416"][min(3, int(t * 4))]
                if x % 64 in range(i * 9 + 18, i * 9 + 22):
                    c = ["#F0D584", "#C69B3E", "#8E6C28", "#5A4219"][min(3, int(t * 4))]
                img.put(x, yc + dy, c)
    img.rect(0, 25, W - 1, 25, "#3E2E24")
    return img



OUTPUTS = {
    "skyline_far": skyline_far,
    "city_mid": city_mid,
    "windows_office": windows_office,
    "wall_lobby": wall_lobby,
    "border_pillar": border_pillar,
    "wall_archive": wall_archive,
    "wall_radicle": wall_radicle,
    "wall_warehouse": wall_warehouse,
    "wall_legacy": wall_legacy,
}


def main(argv):
    preview = argv[argv.index("--preview") + 1] if "--preview" in argv else None
    for name, fn in OUTPUTS.items():
        out = os.path.join(preview, name + ".png") if preview else os.path.join(ROOT, "assets/backgrounds", name + ".png")
        w = PILLAR_W if name == "border_pillar" else W
        write_png([fn().crop(w)], w, H, out, scale=2 if preview else 1)
        print(out)


if __name__ == "__main__":
    main(sys.argv[1:])
