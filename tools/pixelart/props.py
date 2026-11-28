#!/usr/bin/env python3
"""Hand-drawn props, pickups and small effects (late-80s style).

Each sheet: (output, palette, [frame grids]); frames are appended horizontally.
'.' is transparent. Sizes and frame counts follow assets/sprites/sprites.json.
Outlines for pickups/projectiles are added by gen_placeholders.sh (outline_sheet).
Usage: tools/pixelart/props.py [--preview DIR]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from canvas import hex_rgba, write_png  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

PLANT = """
......a.........
.....ab....a....
....abc...ab....
..a.abc..abc..a.
.ab.abcaabc..ab.
.abcabcabbc.abc.
..abbcabcbcabc..
a..abcbbcbcbc..a
ab.abccbcbccb.ab
abcaabcbcccbcabc
.abcabcbccbcabc.
..abcbccbcbcbc..
...abcbcccbcc...
..aabcccccccbb..
.abcbccdcdccbcb.
..bccdcdddcdcb..
...cddddddddc...
..eeeeeeeeeeee..
..ghhhhhhhhhhg..
...gffffffffg...
...gfeffffffg...
...gfeffffffg...
....gffffffg....
....gggggggg....
"""

MONITOR = """
.aaaaaaaaaaaaaa.
abbbbbbbbbbbbbbc
abddddddddddddbc
abdeeeeeedddddbc
abddddddddddddbc
abdeeeeeeeeeddbc
abddddddddddddbc
abdeeeedddfdddbc
abddddddddddddbc
abbbbbbbbbbbgbbc
.cccccccccccccc.
......cbbc......
......cbbc......
....aabbbbaa....
...abbbbbbbbc...
...cccccccccc...
"""

FILING = """
.aaaaaaaaaaaaaa.
abbbbbbbbbbbbbbc
abddddddddddddbc
abdbbbbbbbbbbdbc
abdbbbeeeebbbdbc
abdbbbbffbbbbdbc
abddddddddddddbc
abbbbbbbbbbbbbbc
abddddddddddddbc
abdbbbbbbbbbbdbc
abdbbbeeeebbbdbc
abdbbbbffbbbbdbc
abddddddddddddbc
abbbbbbbbbbbbbbc
abddddddddddddbc
abdbbbbbbbbbbdbc
abdbbbeeeebbbdbc
abdbbbbffbbbbdbc
abdbbbbbbbbbbdbc
abddddddddddddbc
abbbbbbbbbbbbbbc
abbbbbbbbbbbbbbc
.cccccccccccccc.
..dd........dd..
"""

NEON = """
aaaaaaaaaaaaaaaa
bcccccccccccccbb
bddddddddddddddb
beeeeeeeeeeeeeeb
bddddddddddddddb
.bbbbbbbbbbbbbb.
"""

# Legacy zone: a hanging bulb in a brass cage (replaces the neon there).
BULB = """
.......aa.......
.......aa.......
......bbbb......
.....bBBBBb.....
....c.deed.c....
....cdeffedc....
....cdeffedc....
....c.deed.c....
.....c.dd.c.....
......cccc......
"""


def boiler():
    """The database of the legacy hall: a riveted copper boiler (48x80) on brass feet,
    a sight glass with records rising, two gauges, a safety valve. Letter grid."""
    import math
    w, h = 48, 80
    g = [["."] * w for _ in range(h)]
    top, bottom, x0, x1 = 14, 72, 4, 43
    for y in range(top, bottom):
        for x in range(x0, x1 + 1):
            t = (x - x0) / (x1 - x0)
            light = math.cos((t - 0.72) * math.pi * 0.95)       # lit from the right
            k = max(0, min(4, int((light * 0.85 + 0.12) * 5)))
            g[y][x] = "12345"[k]
            if (y - top) % 18 in (0, 1):
                g[y][x] = "yY"[(y - top) % 18 == 0] if light > 0.3 else "z"
    for y in range(top - 9, top):                                  # dome
        for x in range(x0, x1 + 1):
            if ((x - 23.5) / 20) ** 2 + ((y - top) / 9) ** 2 <= 1:
                t = (x - x0) / (x1 - x0)
                light = math.cos((t - 0.72) * math.pi * 0.95)
                g[y][x] = "zyyYY"[max(0, min(4, int((light * 0.85 + 0.12) * 5)))]
    for y in range(0, top - 8):                                    # safety valve
        for x in range(21, 27):
            g[y][x] = "i" if x < 24 else "I"
    for x in range(19, 29):
        g[1][x] = "Y"
    for y in range(28, 58):                                        # sight glass
        for x in range(18, 30):
            edge = x in (18, 29) or y in (28, 57)
            g[y][x] = "Y" if edge else ("v" if (y + x // 3) % 7 else "V")
    for y in range(32, 56, 6):
        for x in range(20, 28):
            g[y][x] = "p"                                          # records rising
    for cx, cy in ((10, 22), (37, 22)):                            # gauges
        for y in range(cy - 4, cy + 5):
            for x in range(cx - 4, cx + 5):
                d = math.hypot(x - cx, y - cy)
                if d <= 4.4:
                    g[y][x] = "o" if d > 3.4 else "p"
        g[cy][cx] = "r"; g[cy - 1][cx + 1] = "r"; g[cy - 2][cx + 2] = "r"
    for y in range(top, bottom, 18):                               # rivets
        for x in range(x0 + 2, x1, 5):
            g[y + 2][x] = "Y"
    for y in range(bottom, h):                                     # brass feet and base
        for x in range(x0 + 2, x1 - 1):
            if y < bottom + 2 or x in range(x0 + 2, x0 + 8) or x in range(x1 - 7, x1 - 1):
                g[y][x] = "y" if y == bottom else "z"
    for y in range(h):                                             # outline
        for x in range(w):
            if g[y][x] == "." and any(0 <= x + dx < w and 0 <= y + dy < h and g[y + dy][x + dx] not in ".k"
                                      for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                g[y][x] = "k"
    return "\n".join("".join(r) for r in g)


BOILER = boiler()

TERMINAL = ["""
...aaaaaaaaaa...
...abbbbbbbbc...
...abddddddbc...
...abdeeeedbc...
...abddddddbc...
...abdeedddbc...
...abddddddbc...
...abdeeeedbc...
...abddddddbc...
...abbbbbbbbc...
...abbbbbbbbc...
...abhbbibbbc...
...abbbbbbbbc...
..aaaaaaaaaaaa..
..affffffffffc..
..afgfgfgfgffc..
..affffffffffc..
...abbbbbbbbc...
...abbbbbbbbc...
...abbbbbbbbc...
..cccccccccccc..
.cbbbbbbbbbbbbc.
.cbbbbbbbbbbbbc.
.cccccccccccccc.
""", """
...aaaaaaaaaa...
...abbbbbbbbc...
...abrrrrrrbc...
...abrrrrrwbc...
...abrrrrwrbc...
...abrwrwrrbc...
...abrrwrrrbc...
...abrrrrrrbc...
...abrrrrrrbc...
...abbbbbbbbc...
...abbbbbbbbc...
...abhbbibbbc...
...abbbbbbbbc...
..aaaaaaaaaaaa..
..affffffffffc..
..afgfgfgfgffc..
..affffffffffc..
...abbbbbbbbc...
...abbbbbbbbc...
...abbbbbbbbc...
..cccccccccccc..
.cbbbbbbbbbbbbc.
.cbbbbbbbbbbbbc.
.cccccccccccccc.
"""]

CABINET = ["""
aaaaaaaaaaaaaaaaaaaaaaaa
abbbbbbbbbbbbbbbbbbbbbbc
abddddddddddcdddddddddbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbeeeebbdcdbeeeebbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbffffbbbbbbbdbc
abdbbbbbbbfoofbbbbbbbdbc
abdbbbbbbbfOofbbbbbbbdbc
abdbbbbbbbffffbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbeeeebbdcdbeeeebbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abdbbbbbbbbdcdbbbbbbbdbc
abddddddddddcdddddddddbc
abbbbbbbbbbbbbbbbbbbbbbc
acccccccccccccccccccccc.
.cc..................cc.
""", """
aaaaaaaaaaaaaaaaaaaaaaaa
abbbbbbbbbbbbbbbbbbbbbbc
bdkkkkkkkkkkkkkkkkkkkkdb
bdkjjjjjjjjjjjjjjjjjjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjjjjjjjjjjjjjjjjjjkdb
bdkkkkkkkkkkkkkkkkkkkkdb
bdkkkkkkkkkkkkkkkkkkkkdb
bdkjjjjjjjjjjjjjjjjjjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjjjjjjjjjjgggjjjjjkdb
bdkkkkkkkkkkkgGgkkkkkkdb
bdkkkkkkkkkkkgggkkkkkkdb
bdkjjjjjjjjjjjjjjjjjjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjjjjjjjjjjjjjjjjjjkdb
bdkkkkkkkkkkkkkkkkkkkkdb
bdkkkkkkkkkkkkkkkkkkkkdb
bdkjjjjjjjjjjjjjjjjjjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjkkkkkkkkkkkkkkkkjkdb
bdkjjjjjjjjjjjjjjjjjjkdb
bdkkkkkkkkkkkkkkkkkkkkdb
bdkkkkkkkkkkkkkkkkkkkkdb
bdkkkkkkkkkkkkkkkkkkkkdb
bddddddddddddddddddddddb
abbbbbbbbbbbbbbbbbbbbbbc
acccccccccccccccccccccc.
.cc..................cc.
"""]

ELEVATOR = """
rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr
RRRRRRRRRRRRRggggRRRRRRRRRRRRRRR
rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr
aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
abbbbbbbbbbbbbbbbbbbbbbbbbbbbbbc
abcaaaaaaaaaaaaaaaaaaaaaaaaaabbc
abcadddddddddddeedddddddddddcbbc
abcaddfddddddddeedfdddddddddcbbc
abcaddfddddddddeeddfddddddddcbbc
abcadddfdddddddeedddfdddddddcbbc
abcaddddfddddddeeddddfddddddcbbc
abcadddddfdddddeedddddfdddddcbbc
abcaddddddfddddeeddddddfddddcbbc
abcadddddddfdddeedddddddfdddcbbc
abcaddddddddfddeeddddddddfddcbbc
abcadddddddddfdeedddddddddfdcbbc
abcaddddddddddfeeddddddddddfcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcaddddddddddheehddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abcadddddddddddeedddddddddddcbbc
abccccccccccccccccccccccccccccbc
cccccccccccccccccccccccccccccccc
"""

# --- Pickups (10x10) ---------------------------------------------------------------
COIN = ["""
...aaaa...
..abbbbc..
.abdbbbbc.
abdbbebbbc
abdbeeebbc
abdbbebbbc
abbbbebbbc
.abbbbbbc.
..cbbbbc..
...cccc...
""", """
....aa....
...abbc...
...adbc...
..adbbbc..
..adebbc..
..adebbc..
..abbbbc..
...abbc...
...abbc...
....cc....
""", """
....ac....
....ac....
....ac....
....ac....
....ac....
....ac....
....ac....
....ac....
....ac....
....ac....
"""]
COIN.append(COIN[1])

RECORD = ["""
..........
..........
aaaaaaaaaa
abbcbbcbbc
adbcdbcdbc
abbcbbcbbc
aaaaaaaaaa
..........
..........
..........
""", """
..........
..........
aaaaaaaaaa
aeecbecebc
aeecebceec
aeecbbcebc
aaaaaaaaaa
..........
..........
..........
"""]

PATCH = ["""
..........
.aaaaaaaa.
abbbccbbbc
abbbccbbbc
abccccccbc
abccccccbc
abbbccbbbc
abbbccbbbc
.dddddddd.
..........
""", """
..........
.aaaaaaaa.
aebbccbbbc
abbbccbbbc
abccccccbc
abccccccbc
abbbccbbbc
abbbccbbec
.dddddddd.
..........
"""]

BADGE = ["""
..r....r..
...r..r...
....rr....
.aaaaaaaa.
.arrrrrrb.
.acccwwwb.
.acccdddb.
.acccwwwb.
.abbbbbbb.
..........
""", """
..r....r..
...r..r...
....rr....
.aaaaaaaa.
.arrrrrrb.
.acccwwwb.
.acccdddb.
.acccwwwb.
.abbbbbbe.
..........
"""]

EXTENSION = ["""
aaaaaaaaaa
.bbbbbbbb.
.bcccdccb.
..bcddcb..
...bddb...
...bccb...
..bcccdb..
.bccdddcb.
.bbbbbbbb.
aaaaaaaaaa
""", """
aaaaaaaaaa
.bbbbbbbb.
.bcccccb..
..bcccb...
...bdcb...
...bccb...
..bcdddb..
.bcdddddb.
.bbbbbbbb.
aaaaaaaaaa
"""]

BACKUP = ["""
aaaaaaaaa.
abbwwwwbcc
abbwwkwbbc
abbwwkwbbc
abbbbbbbbc
abrrrrrrbc
abrffrrrbc
abrfrrrrbc
abrrrrrrbc
acccccccc.
""", """
aaaaaaaaa.
abbwwwwbcc
abbwwkwbbc
abbwwkwbbc
abbbbbbbbc
abrrrrrrbc
abrrrffrbc
abrrrfrrbc
abrrrrrrbc
acccccccc.
"""]

CARD = ["""
........
........
rraaaaaa
rrbbbbbb
rrbcccbb
rrbbbbbb
........
........
""", """
........
..rrrr..
..raar..
..abba..
..abca..
..abba..
..abba..
........
"""]

XLS = ["""
aaaaaaaa
abbbbbba
abcbcbca
abbbbbba
abcbcbca
abbbbbba
abcbcbca
aaaaaaaa
""", """
...aa...
..abba..
.abcbba.
abbbbcba
abcbbbba
.abbcba.
..abba..
...aa...
"""]

# Punch card thrown by the Legacy keeper: beige card, cut corner, holes; spinning.
PUNCH = ["""
.aaaaaaa
abbbbbba
abcbbcba
abbcbbba
acbbbcba
abbcbbba
abcbbbca
aaaaaaaa
""", """
...aa...
..abba..
.abcbba.
abbbbcba
acbbbbba
.abcbba.
..abba..
...aa...
"""]

HAZARD = ["""
................
................
....s.......s...
...s.s.....s....
..s...s...s.....
.......s.s......
........s.......
................
................
................
aabbaabbaabbaabb
abbaabbaabbaabba
cccccccccccccccc
dddddddddddddddd
cdcdcdcdcdcdcdcd
dddddddddddddddd
""", """
................
.......S........
....S..S....S...
...S.S.S...S.S..
..S...S...S...S.
.......S.S......
........S.......
.......S........
................
................
aabbaabbaabbaabb
abbaabbaabbaabba
cccccccccccccccc
dddddddddddddddd
cdcdcdcdcdcdcdcd
dddddddddddddddd
"""]

# --- Boss effects ---------------------------------------------------------------------
QUOTE = """
.aaaaaaaa...
.abbbbbbaa..
.abccccbbba.
.abbbbbbbba.
.abccccccba.
.abbbbbbbba.
.abcccbddba.
.abbbbbddba.
.abbbbbbbba.
.aaaaaaaaaa.
"""
INVOICE = """
.aaaaaaaa...
.abbbbbbaa..
.abccccbbba.
.abbbbbbbba.
.abrrrrrrba.
.abrwrwrrba.
.abrrrrrrba.
.abbbbbbbba.
.abccbcccba.
.aaaaaaaaaa.
"""
PACKAGE = """
............
.aaaaaaaaaa.
abbbbccbbbbd
abbbbccbbbbd
addddeedddde
adddeggeddde
addeggggedde
adddeggeddde
addddeeddddd
adddddddddde
adddddddddde
.eeeeeeeeee.
"""
CLAUSE = """
.aaaaaaaaaaaaaa.
abbbbbbbbbbbbbbc
acccccccccccccca
..dddddddddddd..
..deeeeeeeeeed..
..dddddddddddd..
..deeeeeeeeedd..
..dddddddddddd..
..deeeeeeeeeed..
..dddddddddddd..
..deeeeeeddddd..
..dddddddddddd..
..deeeeeeeeeed..
..dddddddddddd..
..deeeeeeeeddd..
..dddddddddddd..
..deeeeeeeeeed..
..dddddddddddd..
..deeeeeeddddd..
..dddddddddddd..
..dddddddddddd..
..ddddddddrrrd..
..dddddddrRRRr..
..ddeeeeerRrRr..
..dddddddrRRRr..
..ddddddddrrrd..
..dddddddddddd..
..dddddddddddd..
..dddddddddddd..
acccccccccccccca
abbbbbbbbbbbbbbc
.aaaaaaaaaaaaaa.
"""


# Manager in Call: a floating video-call window, the manager with a headset.
CALL = """
................................
................................
.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.
abbbbbbbbbbbbbbbbbbbbbbbbbbbbbbc
abrrbyybggbbbbbbbbbbbbbbbbbbbbbc
abbbbbbbbbbbbbbbbbbbbbbbbbbbbbbc
abxxxxxxxxxxxxxxxxxxxxxxxxxxxxbc
abxXXXXXXXXXXXXXXXXXXXXXXXXXXxbc
abxXXXXXXXXXXhhhhhXXXXXXXXXXXxbc
abxXXXXXXXXXhHHHHHhXXXXXXXXXXxbc
abxXXXXXXXXhHHHiiHHhXXXXXXXXXxbc
abxXXXXXXXkhHssSSSSSkXXXXXXXXxbc
abxXXXXXXXkhsSSSSSSSkXXXXXXXXxbc
abxXXXXXXXkssSeSSeSSkXXXXXXXXxbc
abxXXXXXXXXsSSSSSSSlXXXXXXXXXxbc
abxXXXXXXXXsSSSSSSSlkXXXXXXXXxbc
abxXXXXXXXXXsSSmmSSkkXXXXXXXXxbc
abxXXXXXXXXXXsSSSSkXXXXXXXXXXxbc
abxXXXXXXXXXXXsSSsXXXXXXXXXXXxbc
abxXXXXXXjjjjjwtwjjjjjXXXXXXXxbc
abxXXXXXjjjjjjwtwjjjjjjXXXXXXxbc
abxXXXXjjjjjjjwTwjjjjjjjXXXXXxbc
abxXXXXjjjjjjjjtjjjjjjjjXXXXXxbc
abxxxxxxxxxxxxxxxxxxxxxxxxxxxxbc
abbbbbbbbbbbbbbbbbbbbbbbbbbbbbbc
abbbbbbbbbbbzzbbzzbbffbbbbbbbbbc
abbbbbbbbbbbzzbbzzbbffbbbbbbbbbc
.cccccccccccccccccccccccccccccc.
................................
................................
................................
................................
"""
CALL_F = CALL.replace("abxXXXXXXXXXXhhhhhXXXXXXXXXXXxbc", "abxXXXXXXXXXXhhhhhXXXXXXXXXXXxbc").replace(
    "abxXXXXXXXkhHssSSSSSkXXXXXXXXxbc", "abxXXXXXXXhhHssSSSSSkXXXXXXXXxbc").replace(
    "abxXXXXXXXkhsSSSSSSSkXXXXXXXXxbc", "abxXXXXXXhHhsSSSSSSSkXXXXXXXXxbc").replace(
    "abxXXXXXXXkssSeSSeSSkXXXXXXXXxbc", "abxXXXXXXhHssSeSSeSSkXXXXXXXXxbc").replace(
    "abxXXXXXXXXsSSSSSSSlXXXXXXXXXxbc", "abxXXXXXXhHsSSSSSSSlXXXXXXXXXxbc").replace(
    "abxXXXXXXXXsSSSSSSSlkXXXXXXXXxbc", "abxXXXXXXhHHsSSSSSSlkXXXXXXXXxbc").replace(
    "abxXXXXXXXXXsSSmmSSkkXXXXXXXXxbc", "abxXXXXXXXhHHsSmmSSkkXXXXXXXXxbc").replace(
    "abxXXXXXXjjjjjwtwjjjjjXXXXXXXxbc", "abxXXXXXXjjjjjwwwjjjjjXXXXXXXxbc").replace(
    "abxXXXXXjjjjjjwtwjjjjjjXXXXXXxbc", "abxXXXXXjjjjjjwwwjjjjjjXXXXXXxbc").replace(
    "abxXXXXjjjjjjjwTwjjjjjjjXXXXXxbc", "abxXXXXjjjjjjjjwjjjjjjjjXXXXXxbc").replace(
    "abxXXXXjjjjjjjjtjjjjjjjjXXXXXxbc", "abxXXXXjjjjjjjjjjjjjjjjjXXXXXxbc")
CALL_BASE = dict(a="#4A505A", b="#1E2226", c="#101216", r="#FF5A4A", y="#F2C230", g="#5CE08A",
                 h="#2A1E16", H="#3B2F2A", i="#56463E", s="#A8643E", S="#DC9A70", l="#F0BC90", e="#2A1410",
                 m="#A8584A", k="#141418", j="#5A5F66", w="#EEF2F6", t="#C8A040", T="#8A6A1E",
                 z="#8A96A8", f="#AF2318")
CALL_F_BASE = dict(CALL_BASE, h="#3E2412", H="#6B4A2A", i="#8A6440", m="#B8404A", j="#44484F")
SCREEN = [dict(x="#2A5A90", X="#3A6EA5"), dict(x="#3A6EA5", X="#4A80BA")]

PALETTES = {
    "plant": dict(a="#7CD07C", b="#4AA85E", c="#2F7A45", d="#1E5430", e="#E08A56", f="#C06A3A", g="#7A3A1C",
                  h="#3A2418"),
    "monitor": dict(a="#4A505A", b="#2A2E36", c="#16181E", d="#1E5A70", e="#9FF0FF", f="#5CE08A", g="#5CE08A"),
    "filing": dict(a="#A4AAB2", b="#7A8088", c="#4E545C", d="#62686F", e="#D8DCE0", f="#E8E4D0"),
    "neon": dict(a="#303438", b="#50565E", c="#DCE6F2", d="#F4F8FF", e="#FFFFFF"),
    "bulb": dict(a="#2A2420", b="#C69B3E", B="#8E6C28", c="#6B5020", d="#FFD27A", e="#FFE9B0", f="#FFFFFF"),
    "boiler": {"1": "#4A2416", "2": "#7A3C20", "3": "#AD5F30", "4": "#C97A42", "5": "#E4A468",
               "y": "#C69B3E", "Y": "#F0D584", "z": "#6B5020", "i": "#56605F", "I": "#7E8781",
               "v": "#3D7364", "V": "#6BA88C", "p": "#E9DDBF", "o": "#C69B3E", "r": "#AF2318", "k": "#0E0A09"},
    "terminal": dict(a="#4A505A", b="#2A2E36", c="#16181E", d="#3A4250", e="#5A6272", f="#3A3F4A", g="#8A8F96",
                     h="#5CE08A", i="#38C8E0", r="#AF2318", w="#FFFFFF"),
    "cabinet": dict(a="#8A9098", b="#5A6068", c="#3A3F46", d="#4A5058", e="#A8AEB6", f="#2A2E34", o="#FF9A3C",
                    O="#FFE0A0", j="#2A2E34", k="#1C2026", g="#2A5A3A", G="#5CE08A"),
    "elevator": dict(a="#50565E", b="#2A2E36", c="#1C2026", d="#8A8F96", e="#6E747C", f="#A8AEB6", g="#5CE08A",
                     h="#C8CCD0", r="#AF2318", R="#D8402E"),
    "coin": dict(a="#FFF3A0", b="#F2C230", c="#A8741A", d="#FFE070", e="#C98A1B"),
    "record": dict(a="#1C2230", b="#38C8E0", c="#1C2230", d="#FFFFFF", e="#9FF0FF"),
    "patch": dict(a="#FFFFFF", b="#E4E8EE", c="#2FA35A", d="#A8AEB8", e="#FFFFFF"),
    "badge": dict(r="#AF2318", a="#FFFFFF", b="#C8CCD0", c="#3A4250", w="#8A9AB0", d="#5A6A80", e="#FFFFFF"),
    "extension": dict(a="#F2C230", b="#9FB4C8", c="#1C2230", d="#FFF3A0"),
    "backup": dict(a="#3A4250", b="#1C2230", c="#101418", w="#E8ECF0", k="#1C2230", r="#AF2318", f="#FFFFFF"),
    "card": dict(r="#AF2318", a="#FFFFFF", b="#EEEEEE", c="#8A96A8"),
    "xls": dict(a="#1E7A45", b="#CFEBD9", c="#5CB080"),
    "punch": dict(a="#6E5A3A", b="#E9DDBF", c="#3A2C1E"),
    "hazard": dict(a="#F2C230", b="#1A1A1A", c="#3A3A3A", d="#2A2A2A", s="#FFF3A0", S="#FF9A3C"),
    "quote": dict(a="#8A96A8", b="#FFFFFF", c="#9FB4C8", d="#2FA35A"),
    "invoice": dict(a="#8A96A8", b="#FFFFFF", c="#9FB4C8", r="#FF9A3C", w="#FFFFFF"),
    "package": dict(a="#E0C088", b="#C8A070", c="#E8DCC0", d="#A07A4A", e="#6E5030", g="#5CE08A"),
    "archive_bin": dict(a="#E8C890", b="#D0A060", c="#C08A4A", d="#7A5428", w="#FFFFFF", k="#8A7A68",
                        s="#4A6A9A", h="#5A3E1E", p="#F4F0E4", q="#C8C2B0", y="#E8B830"),
    "clause": dict(a="#A89870", b="#C8B890", c="#E8D8B0", d="#E8D8B0", e="#8A7A5A", r="#6E140C", R="#AF2318"),
}

# Breakable archive bin (map 'b'): cardboard bin overflowing with paper. Frame 1: hit,
# the papers jump. Cream and blue strap, unlike the solid brown boxes (tile 'B').
_BIN_BODY = [
    ".aaaaaaaaaaaaaa.",
    ".bccccccccccccd.",
    ".bcccwwwwwwcccd.",
    ".bcccwkkkkwcccd.",
    ".bcccwwwwwwcccd.",
    ".bssssssssssssd.",
    ".bccccccccccccd.",
    ".bcccccchhccccd.",
    ".bccccccccccccd.",
    ".dddddddddddddd.",
    "................",
]
ARCHIVE_BIN = [
    "\n".join([
        "................",
        "....pp....qp....",
        "...ppqp..ppp.y..",
        "..qpppqppqppyy..",
        "..ppppppppppyy..",
    ] + _BIN_BODY),
    "\n".join([
        "..p......qp..y..",
        "...pq...pp..yy..",
        "....pp.q........",
        "..q....ppq..y...",
        "...pppppp.pp....",
    ] + _BIN_BODY),
]

SHEETS = [
    ("assets/sprites/deco/plant.png", "plant", [PLANT]),
    ("assets/sprites/deco/monitor.png", "monitor", [MONITOR]),
    ("assets/sprites/deco/filing_cabinet.png", "filing", [FILING]),
    ("assets/sprites/deco/neon.png", "neon", [NEON]),
    ("assets/sprites/deco/bulb.png", "bulb", [BULB]),
    ("assets/sprites/deco/boiler.png", "boiler", [BOILER]),
    ("assets/sprites/deco/commit_terminal.png", "terminal", TERMINAL),
    ("assets/sprites/deco/cabinet.png", "cabinet", CABINET),
    ("assets/sprites/deco/elevator.png", "elevator", [ELEVATOR]),
    ("assets/sprites/props/archive_bin.png", "archive_bin", ARCHIVE_BIN),
    ("assets/sprites/pickups/budget.png", "coin", COIN),
    ("assets/sprites/pickups/record.png", "record", RECORD),
    ("assets/sprites/pickups/patch.png", "patch", PATCH),
    ("assets/sprites/pickups/badge.png", "badge", BADGE),
    ("assets/sprites/pickups/extension.png", "extension", EXTENSION),
    ("assets/sprites/pickups/backup.png", "backup", BACKUP),
    ("assets/sprites/projectiles/business_card.png", "card", CARD),
    ("assets/sprites/projectiles/excel_sheet.png", "xls", XLS),
    ("assets/sprites/projectiles/punch_card.png", "punch", PUNCH),
    ("assets/sprites/props/hazard.png", "hazard", HAZARD),
    ("assets/sprites/boss_fx/quote.png", "quote", [QUOTE]),
    ("assets/sprites/boss_fx/invoice.png", "invoice", [INVOICE]),
    ("assets/sprites/boss_fx/package.png", "package", [PACKAGE]),
    ("assets/sprites/boss_fx/clause.png", "clause", [CLAUSE]),
]


def charged_shot(w, h, phase, big):
    """"Proposta irrinunciabile": a giant glowing business card flying right, with a
    dithered energy trail (the charged swing's shot). Returns a grid of letters."""
    grid = [["."] * w for _ in range(h)]
    cw, ch = (w * 11 // 24, h * 5 // 8)
    cx0, cy0 = w - cw - 2, (h - ch) // 2
    cy = h / 2.0
    # Trail: a tapering, flickering glow behind the card.
    for x in range(0, cx0 + 2):
        t = x / max(1, cx0)
        half = (ch / 2.0 + 1) * t + 0.5
        for y in range(h):
            d = abs(y + 0.5 - cy)
            if d <= half:
                inner = d <= half * 0.45
                on = (x + y + phase) % 2 == 0 or inner
                if on:
                    grid[y][x] = ("W" if big else "b") if inner and t > 0.5 else ("b" if inner else "c")
    # Halo around the card.
    for y in range(cy0 - 1, cy0 + ch + 1):
        for x in range(cx0 - 1, cx0 + cw + 1):
            if 0 <= y < h and 0 <= x < w:
                grid[y][x] = "a"
    # The card: white, the Radicle-red stripe, text lines.
    for y in range(cy0, cy0 + ch):
        for x in range(cx0, cx0 + cw):
            grid[y][x] = "w"
    for y in range(cy0, cy0 + ch):
        for x in range(cx0, cx0 + max(2, cw // 5)):
            grid[y][x] = "r"
    tx0 = cx0 + max(2, cw // 5) + 2
    for i, y in enumerate(range(cy0 + 2, cy0 + ch - 1, 2)):
        length = cw - (tx0 - cx0) - 2 - (i % 2) * 3
        for x in range(tx0, tx0 + max(2, length)):
            grid[y][x] = "k"
    # Sparks (big shot): around the halo, alternating per frame.
    if big:
        for sx, sy in ((cx0 - 4, cy0 - 3), (cx0 + cw // 2, cy0 - 3), (cx0 + 3, cy0 + ch + 2), (w - 2, cy0 - 2)):
            x, y = sx + (phase * 2), sy
            if 0 <= y < h and 0 <= x < w:
                grid[y][x] = "W"
    return "\n".join("".join(r) for r in grid)


CHARGED = [
    ("assets/sprites/projectiles/charged_shot.png", 32, 16, False,
     dict(a="#E8C040", b="#FFE27A", c="#FFE27A90", w="#FFFFFF", r="#AF2318", k="#8A96A8", W="#FFFFFF")),
    ("assets/sprites/projectiles/charged_shot_big.png", 48, 24, True,
     dict(a="#9FF0FF", b="#FFE27A", c="#9FF0FF90", w="#FFFFFF", r="#AF2318", k="#8A96A8", W="#FFFFFF")),
]


CALLS = [
    ("assets/sprites/enemies/manager_in_call.png", CALL, CALL_BASE),
    ("assets/sprites/enemies/manager_in_call_f.png", CALL_F, CALL_F_BASE),
]


def tint(frame, color, amount=0.4):
    c = hex_rgba(color)
    out = bytearray(frame)
    for i in range(0, len(out), 4):
        if out[i + 3]:
            for k in range(3):
                out[i + k] = int(out[i + k] * (1 - amount) + c[k] * amount)
    return out


def frame_bytes(text, pal, w, h, name):
    rows = [r for r in text.strip("\n").split("\n")]
    assert len(rows) == h, "%s: %d rows, expected %d" % (name, len(rows), h)
    out = bytearray()
    for y, row in enumerate(rows):
        assert len(row) == w, "%s row %d: width %d, expected %d" % (name, y, len(row), w)
        for ch in row:
            out += bytes(hex_rgba(pal[ch])) if ch != "." else b"\0\0\0\0"
    return out


def main(argv):
    preview = argv[argv.index("--preview") + 1] if "--preview" in argv else None
    for path, pal_name, frames in SHEETS:
        rows = frames[0].strip("\n").split("\n")
        w, h = len(rows[0]), len(rows)
        data = [frame_bytes(f, PALETTES[pal_name], w, h, "%s[%d]" % (path, i)) for i, f in enumerate(frames)]
        out = os.path.join(preview, os.path.basename(path)) if preview else os.path.join(ROOT, path)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        write_png(data, w, h, out, scale=8 if preview else 1)
        print(out)
    for path, w, h, big, pal in CHARGED:
        data = [frame_bytes(charged_shot(w, h, ph, big), pal, w, h, path) for ph in (0, 1)]
        out = os.path.join(preview, os.path.basename(path)) if preview else os.path.join(ROOT, path)
        write_png(data, w, h, out, scale=8 if preview else 1)
        print(out)
    for path, art, base in CALLS:
        f0, f1 = (frame_bytes(art, dict(base, **scr), 32, 32, path) for scr in SCREEN)
        data = [f0, f1, tint(f1, "#FF9A3C")]
        out = os.path.join(preview, os.path.basename(path)) if preview else os.path.join(ROOT, path)
        write_png(data, 32, 32, out, scale=8 if preview else 1)
        print(out)


if __name__ == "__main__":
    main(sys.argv[1:])
