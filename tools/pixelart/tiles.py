#!/usr/bin/env python3
"""Hand-drawn 16x16 tiles (late-80s style) -> assets/tiles/office_tiles.png (8x3).
(Tiles 19-22 are variants of the archive shelf and floor.)

Each tile is a grid with its own small palette ('.' = transparent). Floors tile
horizontally, walls in both directions (edges are drawn to match). The atlas
order is fixed by LevelMap.TILE_* constants.
Usage: tools/pixelart/tiles.py [--preview DIR]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from canvas import hex_rgba, write_png  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = "assets/tiles/office_tiles.png"

TILES = [
    # 0 floor_a: sandstone slabs (sandbox / classic).
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
bccccccccccccccd
bccccdcccccccccd
bcccccccccccdccd
bccdcccccccccccd
bccccccccccccccd
ddddddddddddddde
eeeeeeeeeeeeeeee
bbbbbbbdbbbbbbbb
ccccccceccccccbc
cccdcccebcccccbc
ccccccceccccdcbc
cdcccccebcccccbc
ccccccceccccccbc
ddddddddddddddde
""", dict(a="#DCCCA4", b="#BCAC88", c="#A08E6E", d="#7E6E54", e="#5A4E3C")),
    # 1 wall_a: grey concrete panels with a vertical seam and bolts.
    ("""
cccccccdbccccccc
cbcccccdbcccccbc
cccccccdbccccccc
cccccccdbccccccc
ccccaccdbccccccc
cccccccdbcccaccc
cccccccdbccccccc
cccccccdbccccccc
cccccccdbccccccc
cccccccdbccccccc
cacccccdbccccccc
cccccccdbccccacc
cccccccdbccccccc
cccccccdbccccccc
cbcccccdbcccccbc
dddddddddddddddd
""", dict(a="#727780", b="#6A6F78", c="#5B5F66", d="#464A50")),
    # 2 platform_a: a desk top (wood, grain), with the front edge and shadow.
    ("""
aaaaaaaaaaaaaaaa
bbbbcbbbbbbbbcbb
bbbbbbbbccbbbbbb
dddddddddddddddd
eeeeeeeeeeeeeeee
.f.f.f.f.f.f.f.f
................
................
................
................
................
................
................
................
................
................
""", dict(a="#C09468", b="#9A7048", c="#84603C", d="#5E4028", e="#3A2818", f="#00000055")),
    # 3 ladder: steel rails with round rungs.
    ("""
..abc......abc..
..abc......abc..
..abc......abc..
..abcaaaaaaabc..
..abbbbbbbbbbc..
..abccccccccbc..
..abc......abc..
..abc......abc..
..abc......abc..
..abc......abc..
..abc......abc..
..abcaaaaaaabc..
..abbbbbbbbbbc..
..abccccccccbc..
..abc......abc..
..abc......abc..
""", dict(a="#E4E8EE", b="#A8AEB8", c="#6A7078")),
    # 4 floor_b: Radicle tech floor, cyan edge light and panel grid.
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccc
dddddddeddddddde
ddfddddedddfddde
dddddddeddddddde
dddddddeddddddde
eeeeeeeeeeeeeeee
dddddddeddddddde
dddddddeddddddde
ddddfddeddddfdde
dddddddeddddddde
dddddddeddddddde
dddddddeddddddde
dddddddeddddddde
eeeeeeeeeeeeeeee
""", dict(a="#9FF0FF", b="#38C8E0", c="#2A6A88", d="#34405A", e="#262E42", f="#4A5878")),
    # 5 wall_b: dark glass with diagonal reflections.
    ("""
cccccccccccccccc
ccccccccccccbccc
cccccccccccbcccc
ccccccccccbccccc
cccccccccbcccccb
ccccccccbcccccbc
cccccccbcccccbcc
ccccccbcccccbccc
cccccbcccccbcccc
ccccbcccccbccccc
cccbcccccbcccccc
ccbcccccbccccccc
cbcccccbcccccccc
bcccccbccccccccc
cccccbcccccccccc
dddddddddddddddd
""", dict(b="#4A6088", c="#3A4E6E", d="#2C3C56")),
    # 6 platform_b: server rack top with status LEDs.
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
bcgcrcbcccgcbccb
bcccccbcccccbccb
dddddddddddddddd
eeeeeeeeeeeeeeee
.f.f.f.f.f.f.f.f
................
................
................
................
................
................
................
................
................
""", dict(a="#5A606C", b="#3A3F4A", c="#23262E", d="#1A1C22", e="#101216", f="#00000055",
         g="#5CE08A", r="#38C8E0")),
    # 7 root_b: the Radicle roots (decoration, transparent).
    ("""
.......ab.......
.......ab.......
.......ab.......
.......ab.......
.......ab.......
......aab.......
......abb.......
.....aab.ab.....
....aab...ab....
...aab.....ab...
...ab......aab..
..aab.......ab..
..ab.a.......ab.
.ab..ab......ab.
.ab...ab.....ab.
ab.....a......a.
""", dict(a="#D83A2A", b="#AF2318")),
    # 8 floor_lobby: polished marble slabs with veins.
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccd
ccdcccccccccccce
cccddcccccccccce
cccccdcccccbccce
ccccccddcccccbce
ccccccccdcccccce
eeeeeeeeeeeeeeee
cccccccdcccccccc
cccccccdcbcccccc
ccbcccce..dccccc
cccbcccdcccddccc
ccccbccdcccccdcc
cccccccdcccccccd
eeeeeeeeeeeeeeee
""", dict(a="#E6EAF0", b="#C4CAD2", c="#A8AEB8", d="#8E949E", e="#6E747E")),
    # 9 wall_lobby: stone blocks with a darker band.
    ("""
bbbbbbbbbbbbbbbb
ccccccccdccccccc
ccccccccdccccccc
ccacccccdccccacc
ccccccccdccccccc
ccccccccdccccccc
dddddddddddddddd
eeeeeeeeeeeeeeee
dddddddddddddddd
bbbbbbbbbbbbbbbb
cccdcccccccccccc
cccdccccccaccccc
cccdcccccccccccc
cccdcccccccccccc
cccdcccccccccccc
dddddddddddddddd
""", dict(a="#8C929E", b="#848A96", c="#6E7480", d="#5A606B", e="#484D57")),
    # 10 shelf: archive shelving, the plank on top and binders below.
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccc
d..............d
dllmmnnooppllmmd
dLlMmNnOoPpLlMmd
dLlMmNnOoPpLlMmd
dLlMmNnOoPpLlMmd
dLlMwNnOwPpLlMwd
dLlMmNnOoPpLlMmd
dLlMmNnOoPpLlMmd
dLlMmNnOoPpLlMmd
dLlMmNnOoPpLlMmd
dccccccccccccccd
d..............d
d..............d
""", dict(a="#B4BAC2", b="#8A8F96", c="#5E636E", d="#4A4E56",
         l="#4A7CC0", L="#2A5290", m="#C8A040", M="#9A7A28", n="#A84A3A", N="#7A3024",
         o="#3E8A5A", O="#286040", p="#8A8F96", P="#5E636E", w="#E8E8E0")),
    # 11 boxes: cardboard archive box with tape and a label (solid).
    ("""
aaaaaaaaaaaaaaaa
abbbbbbbfbbbbbbc
abbbbbbbfbbbbbbc
abbbbbbbfbbbbbbc
cccccccccccccccc
abbbbbbbbbbbbbbc
abbwwwwwwbbbbbbc
abbwkkkkwbbbbbbc
abbwwwwwwbbbbbbc
abbbbbbbbbbbbbbc
abbbbbbbbbhhhhbc
abbbbbbbbbhbbhbc
abbbbbbbbbhhhhbc
abbbbbbbbbbbbbbc
accccccccccccccc
dddddddddddddddd
""", dict(a="#C8A070", b="#A07A4A", c="#7A5A34", d="#5A4024", f="#D8C8A0", w="#E8E0D0",
         k="#6B5A4A", h="#8A6A40")),
    # 12 floor_archive: worn concrete with cracks and a painted edge line.
    ("""
aaaaaaaaaaaaaaaa
yyyyzzzzyyyyzzzz
cccccccccccccccc
ccccccdccccccccc
cccccdcccccccbcc
ccccdccccccccccc
cccccdddcccccccc
ccccccccdccccccc
cccbccccccccccdc
ccccccccccccccdc
cccccccccccccdcc
ccdccccccbcccccc
ccccccccccccccce
cccccccccccccccc
cbcccccccccccccc
eeeeeeeeeeeeeeee
""", dict(a="#7E7E7A", b="#6E6E6A", c="#5A5A58", d="#484846", e="#3A3A38", y="#C8A030", z="#2A2A28")),
    # 13 wall_archive: concrete blocks, staggered.
    ("""
cccccccdcccccccd
cccacccdcccccccd
cccccccdcccccacd
cccccccdcccccccd
cccccccdcccccccd
cccccccdcccccccd
cccccccdcccccccd
dddddddddddddddd
cccdcccccccdcccc
cccdcccccccdcccc
cccdcccaccccdccc
cccdcccccccdcccc
cccdcccccccdccac
cccdcccccccdcccc
cccdcccccccdcccc
dddddddddddddddd
""", dict(a="#4E5050", c="#404242", d="#303232")),
    # 14 floor_office: blue carpet with a pattern and the skirting edge.
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccc
cdcccdcccdcccdcc
cccecccccccecccc
ccdcccdcccdcccdc
cccccccccccccccc
cdcccdcccdcccdcc
cccccccecccccccc
ccdcccdcccdcccdc
cccccccccccccccc
cdcccdcccdcccdcc
cccecccccccecccc
ccdcccdcccdcccdc
cccccccccccccccc
eeeeeeeeeeeeeeee
""", dict(a="#8A94A8", b="#5A6478", c="#3A4250", d="#323946", e="#4A5264")),
    # 15 glass partition (decoration): frosted glass with a frame and reflections.
    ("""
aaaaaaaaaaaaaaaa
b..............b
b.........c....b
b........c.....b
b.......c......b
b......c.......b
b.....c......c.b
b....c......c..b
b...c......c...b
b..c......c....b
b.c......c.....b
bc......c......b
b......c.......b
b..............b
b..............b
dddddddddddddddd
""", dict(a="#C8D8E8", b="#8A9AAE", c="#E8F2FAAA", d="#6A7A8E")),
]
# Row 2: the warehouse (COMMESSA, logistics sector).
TILES += [
    # 16 floor_warehouse: epoxy floor with the yellow safety line.
    ("""
aaaaaaaaaaaaaaaa
yyyyyyyyyyyyyyyy
YYYYYYYYYYYYYYYY
cccccccccccccccc
ccccccdcccccccbc
cccccccccccccccc
cbccccccccdccccc
cccccccccccccccc
ccccdccccccccccc
cccccccccccbcccc
cccccccccccccccc
ccbccccccdcccccc
cccccccccccccccc
cccccccccccccdcc
ccccccbccccccccc
eeeeeeeeeeeeeeee
""", dict(a="#9AA8A0", y="#F2C230", Y="#B8901C", b="#7E8C84", c="#6A7870", d="#5A6660", e="#46504A")),
    # 17 wall_warehouse: corrugated metal cladding.
    ("""
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
dddddddddddddddd
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
abcbabcbabcbabcb
dddddddddddddddd
""", dict(a="#7A8A9A", b="#5E6E7E", c="#4A5A6A", d="#3A4856")),
    # 18 platform_warehouse: a pallet on an orange rack beam (one-way).
    ("""
aaaaaaaaaaaaaaaa
bcbbbcbbbbcbbbcb
dddddddddddddddd
ffffffffffffffff
gggggggggggggggg
.h.h.h.h.h.h.h.h
................
................
................
................
................
................
................
................
................
................
""", dict(a="#D8B478", b="#B08850", c="#8A6838", d="#6A4E2A", f="#F08A2A", g="#A85A1A", h="#00000055")),
]
# Row 2, continued: archive variants (picked per cell by LevelMap.VARIANTS).
TILES += [
    # 19 shelf_boxes: archive shelving holding two cardboard boxes.
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccc
d..............d
d.xxxxxx.xxxxx.d
d.yyyyyz.yyyyzzd
d.yttyyz.yyyyz.d
d.yttyyz.yttyz.d
d.yyyyyz.yttyz.d
d.yyyyyz.yyyyz.d
d.yyhhyz.yyhhz.d
d.yyyyyz.yyyyz.d
d.zzzzzz.zzzzz.d
dccccccccccccccd
d..............d
d..............d
""", dict(a="#B4BAC2", b="#8A8F96", c="#5E636E", d="#4A4E56",
         l="#4A7CC0", L="#2A5290", m="#C8A040", M="#9A7A28", n="#A84A3A", N="#7A3024",
         o="#3E8A5A", O="#286040", p="#8A8F96", P="#5E636E", w="#E8E8E0", x="#D8B888", y="#B8955E", z="#8A6A3E", t="#F0E8D8", h="#6E5232")),
    # 20 shelf_gap: binders with a gap and one leaning on its neighbour.
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccc
d..............d
dllmm.....nnoo.d
dLlMm....nNnOo.d
dLlMm...nNnNOo.d
dLlMw..nNnNnOw.d
dLlMm.nNnN.nOo.d
dLlMmnNnN..nOo.d
dLlMmNnN...nOo.d
dLlMmnN....nOo.d
dLlMmN.....nOo.d
dccccccccccccccd
d..............d
d..............d
""", dict(a="#B4BAC2", b="#8A8F96", c="#5E636E", d="#4A4E56",
         l="#4A7CC0", L="#2A5290", m="#C8A040", M="#9A7A28", n="#A84A3A", N="#7A3024",
         o="#3E8A5A", O="#286040", p="#8A8F96", P="#5E636E", w="#E8E8E0", x="#000000")),
    # 21 floor_archive_drain: worn concrete with a drain grate.
    ("""
aaaaaaaaaaaaaaaa
yyyyzzzzyyyyzzzz
cccccccccccccccc
ccccccccccccbccc
ccceeeeeeeeeeccc
cccefgfgfgfgfbcc
cccegegegegegbcc
cccefgfgfgfgfbcc
cccegegegegegbcc
cccebbbbbbbbbbcc
ccccccccccccccdc
ccdccccccccccccc
cccccccccccccccc
ccccccccbccccccc
cccccccccccccccc
eeeeeeeeeeeeeeee
""", dict(a="#7E7E7A", b="#6E6E6A", c="#5A5A58", d="#484846", e="#3A3A38", f="#2A2A28", g="#1A1A18",
         y="#C8A030", z="#2A2A28")),
    # 22 floor_archive_stain: worn concrete with an old oil stain and a patch.
    ("""
aaaaaaaaaaaaaaaa
yyyyzzzzyyyyzzzz
cccccccccccccccc
cccccccccccccccc
ccccsssscccccccc
cccsSSSSsscccccc
ccsSSSSSSSsccccc
cccsSSSSSsscccbc
ccccssssscccccbc
cccccccccccccccc
ccccccccchhhhhcc
ccbccccccbhhhhcc
cccccccccbbbbbcc
cccccccccccccccc
ccccdccccccccccc
eeeeeeeeeeeeeeee
""", dict(a="#7E7E7A", b="#6E6E6A", c="#5A5A58", d="#484846", e="#3A3A38", s="#4E4E4C", S="#424240",
         h="#646460", y="#C8A030", z="#2A2A28")),
]
TILES += [("\n".join(["." * 16] * 16), {})] * 1

# --- Legacy machine hall (steampunk zone): riveted iron, brass trims, girders ------
LEGACY = dict(a="#E8C46A", b="#A8802E", c="#4A3618", d="#1E2224", e="#7A817C", f="#545B58",
              g="#6A716D", h="#383E3D", r="#D4AA4C", s="#2A2F2F", v="#3D6E62")
TILES[23] = (
    # 23 floor_legacy: a brass edge over a riveted iron plate.
    """
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccc
deeeeeeeeeeeeeed
dfrffffffffffrfd
dffffffffffffffd
dffgfffffffffffd
dffffffffffffgfd
dffffffffffffffd
dfffffffgffffffd
dffffffffffffffd
dffffffffffffffd
dfrffffffffffrfd
dhhhhhhhhhhhhhhd
dhhhhhhhhhhhhhhd
dddddddddddddddd
""", LEGACY)
TILES += [
    # 24 wall_legacy: dark iron plates, staggered, rivets and a streak of verdigris.
    ("""
dddddddddddddddd
hfffffffdhfffffh
hfrfffffdhfffrfh
hfffffffdhfffffh
hffvffffdhfffffh
hffvffffdhfffffh
hfffffffdhffffvh
hssssssssssssssh
dddddddddddddddd
fffdhffffffffdhf
frfdhffffffrfdhf
fffdhffffffffdhf
fffdhfffvffffdhf
fffdhfffvffffdhf
sssssssssssssssh
dddddddddddddddd
""", LEGACY),
    # 25 girder_legacy: riveted flange on an X lattice (one-way platform).
    ("""
aaaaaaaaaaaaaaaa
eeeeeeeeeeeeeeee
frffffffrfffffff
hhhhhhhhhhhhhhhh
ef....feef....fe
.ef..fe..ef..fe.
..effe....effe..
...ff......ff...
..fhhf....fhhf..
.fh..hf..fh..hf.
fh....hffh....hf
ffffffffffffffff
hhhhhhhhhhhhhhhh
................
................
................
""", LEGACY),
    # 26 floor_legacy_grate: the floor with a vent grate (variant).
    ("""
aaaaaaaaaaaaaaaa
bbbbbbbbbbbbbbbb
cccccccccccccccc
deeeeeeeeeeeeeed
dfrffffffffffrfd
dffffffffffffffd
dffddddddddddffd
dffdsdsdsdsdsffd
dffdsdsdsdsdsffd
dffdsdsdsdsdsffd
dffddddddddddffd
dffffffffffffffd
dfrffffffffffrfd
dhhhhhhhhhhhhhhd
dhhhhhhhhhhhhhhd
dddddddddddddddd
""", LEGACY),
]
TILES += [
    # 27 ladder_legacy: iron rails with rivets, worn rungs.
    ("""
ab............ab
ab............ab
abcccccccccccdab
ab............ab
ab............ab
ar............ar
ab............ab
ab............ab
ab............ab
abcccccccccccdab
ab............ab
ab............ab
ar............ar
ab............ab
ab............ab
ab............ab
""", dict(a="#7A817C", b="#383E3D", c="#6A716D", d="#2A2F2F", r="#D4AA4C")),
]
TILES += [("\n".join(["." * 16] * 16), {})] * 4

# Glass panes get a translucent fill where the grid is '.' inside the frame.
GLASS_FILL = {15: "#9FB4C866"}


def render_tile(index, text, pal):
    rows = [r for r in text.strip("\n").split("\n")]
    assert len(rows) == 16, "tile %d: %d rows" % (index, len(rows))
    out = bytearray()
    for y, row in enumerate(rows):
        assert len(row) == 16, "tile %d row %d: width %d" % (index, y, len(row))
        for x, ch in enumerate(row):
            if ch == ".":
                fill = GLASS_FILL.get(index)
                out += bytes(hex_rgba(fill)) if fill and 0 < x < 15 and 0 < y < 15 else b"\0\0\0\0"
            else:
                out += bytes(hex_rgba(pal[ch]))
    return out


def main(argv):
    preview = argv[argv.index("--preview") + 1] if "--preview" in argv else None
    tiles = [render_tile(i, t, p) for i, (t, p) in enumerate(TILES)]
    # Rows of 8: write each row as a strip, then stack.
    atlas = bytearray()
    for row in (tiles[:8], tiles[8:16], tiles[16:24], tiles[24:32]):
        for y in range(16):
            for t in row:
                atlas += t[y * 64:(y + 1) * 64]
    out = os.path.join(preview, "tiles.png") if preview else os.path.join(ROOT, OUT)
    write_png([atlas], 128, 64, out, scale=6 if preview else 1)
    print(out)


if __name__ == "__main__":
    main(sys.argv[1:])
