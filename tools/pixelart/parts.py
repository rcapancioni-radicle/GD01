"""Hand-drawn parts for the human characters (late-80s coin-op style).

Letters are materials (see canvas.LETTERS), colors come from each character's
palette, so the same parts serve the whole cast. Light comes from the right, the
side the character faces (3/4 view). A 32x48 figure: head on rows 0-14, torso on
16-31, legs to row 44, shoes on 45-47.
"""

# --- Head ----------------------------------------------------------------------
# Face at (FACE_X, FACE_Y) of the canvas (plus the body bob). 13x13, the nose sticks
# out on the right.
FACE_X, FACE_Y = 10, 2
FACE = """
....SSSSS....
..SSSSSSSSS..
.SSSSSSSSSSl.
.SSSSSSSSSSl.
.SSSSSSShhSh.
sSSSSSSoeSSe.
sSSlsSSSSSSSl
sSSlsSSSSSSsl
.SSSlSSSSSSS.
.sSSSSSSSmmS.
..SSSSSSSSSS.
..sSSSSSSSS..
....sSSSSs...
"""

# Hair: (grid, dx, dy) relative to the face origin, drawn over the face.
HAIR = {
    # Side-parted short hair with volume (the client, managers).
    "short": ("""
....hhhhhh....
..hhHHHHHHhh..
.hHHHiiiiHHHh.
hHHHiiIIiHHHh.
hHHHHHiHHHhh..
hHHHHHhh......
hHHh..........
hHh...........
hh............
""", 0, -2),

    # Full short hair following the round skull (Roberto).
    "round": ("""
....hhhhhh....
..hhHHHHHHhh..
.hHHHHiiHHHHh.
hHHHHiiiiHHHHh
hHHHHHHHHHHh..
hHHHHHhhhh....
hHHHHh.h......
hHHHh.........
hHHh..........
hHh...........
hh............
""", 0, -2),
    # Receding hairline: the temples are bare, thin on top (Angelo).
    "receding": ("""
.....hhhh.....
...hhHHHHh....
..hHHHiHHh....
.hHHHiHh......
hHHHHh........
hHHHh.........
hHHh.h........
hHHh..........
hHh...........
hHh...........
hh............
""", 0, -2),
    # Pulled back tight (ponytail / bun are drawn by HAIR_EXTRA).
    "tied": ("""
....hhhhhh....
..hhHHHHHHhh..
.hHHHiiiiHHHh.
hHHHHiiIiHHHHh
hHHHHHHHHHHhh.
hHHHHHHhhh....
hHHHHh........
hHHHh.........
hHHh..........
hHh...........
hh............
""", 0, -2),
    # Bob cut to the jaw with a fringe.
    "bob": ("""
....hhhhhh....
..hhHHHHHHhh..
.hHHHiiiiHHHh.
hHHHiiIIiHHHHh
hHHHHHiiHHHHHh
hHHHHHHHHHhhhh
hHHHHhh...h...
hHHHHh........
hHHHHh........
hHHHHh........
hHHHHh........
hHHHh.........
hHHHh.........
.hhh..........
""", 0, -2),
    # Long hair down to the shoulders.
    "long": ("""
....hhhhhh....
..hhHHHHHHhh..
.hHHHiiiiHHHh.
hHHHiiIIiHHHHh
hHHHHHiiHHHHHh
hHHHHHHHHHhhh.
hHHHHhh...h...
hHHHHh........
hHHHHh........
hHHHHh........
hHHHHh........
hHHHHh........
hHHHHh........
hHHHHh........
hHHHh.........
hHHHh.........
.hhh..........
""", -1, -2),
    # Hood up (the hoodie founder): the hood is the coat color.
    "hood": ("""
...JJJJJJJ....
.JJjjjjjjjJJ..
JjjjhhhhhhjuJ.
JjjhHHiiHHhuJ.
JjjhHHHHHHhh..
JjjhHHHh......
JjjhHh........
Jjjuh.........
Jjju..........
Jjju..........
Jjju..........
JJjj..........
""", -1, -2),
    # Grey, a bit dishevelled (the PC pioneer).
    "messy": ("""
..h.hhhhh.h...
.hhHHHHHHHhh..
.hHHiiHiiHHHh.
hHHHiIIiHHHHh.
hHHHHHiHHhhh..
hHHHHhh.h.....
hHHh..........
hHh...........
hh............
""", 0, -2),

}

HAIR_EXTRA = {
    "ponytail": ("""
..hhh.
.hHHHh
hHHiHh
hHHHh.
hHHHh.
hHHh..
hHHh..
hHHh..
.hHh..
.hHh..
..hh..
""", -4, 1),
    "bun": ("""
.hhhh.
hHHiHh
hHHHHh
hHHHHh
.hhhh.
""", 0, -4),
}

BEARD = {
    # Short full beard with moustache; the lips stay visible.
    "full": ("""
.............
.............
.............
.............
.............
.............
.............
....h.......h
...hHh....hHh
...hHHhhHHHHh
...hHHHHHmmHh
....hHHHHHHh.
.....hhhhhh..
""", 0, 0),
    # Long full beard (the garage founder).
    "long": ("""
.............
.............
.............
.............
.............
.............
.............
....h.......h
...hHh....hHh
...hHHhhHHHHh
...hHHHHHmmHh
...hHHHHHHHh.
...hHHiHHHHh.
....hHHHHHh..
.....hhhhh...
""", 0, 0),
}

GLASSES = {
    # Thin rectangular frames: a top bar and the rims, the eyes stay visible.
    "square": ("""
......ggggggg
......gG.gG.g
""", 0, 5),
    # Round frames.
    "round": ("""
.......gg.gg.
......gG.gG.g
.......gg.gg.
""", 0, 5),
    # Big 70s/80s frames with tinted lenses.
    "big": ("""
.....gggggggg
.....gGG.gGG.
.....gGGggGGg
""", 0, 5),
}

# Back of the head (ladder view), 12x13 at (FACE_X, FACE_Y).
HEAD_BACK = """
...hhhhhh...
.hhHHHHHHhh.
hHHHHiiHHHHh
hHHHHiiHHHHh
hHHHHHHHHHHh
hHHHHHHHHHHh
sHHHHHHHHHHs
SHHHHHHHHHHS
sHHHHHHHHHHs
.hHHHHHHHHh.
.hhHHHHHHhh.
...hSSSSh...
....sSSs....
"""
PONYTAIL_BACK = """
.hh.
hHHh
hHih
hHHh
hHHh
.hh.
"""

# --- Torsos (14 wide, rows 15-30), at (TORSO_X, TORSO_Y) ------------------------
TORSO_X, TORSO_Y = 9, 15
TORSO = {
    # Jacket, white shirt and tie.
    "suit": """
.....sSSSs....
...jjwxwtwjj..
.JjjjjwxtTjjuj
JjjjjjjWttjjuv
JjjjjjjjtTjjuv
JjjjjjJjTtJjuv
JjjjjjjJjtJjuv
JjjjjjjjJjjjuv
JjjjjjjjjyjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjyjjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
PJjjjjjjjjjjjJ
PPJJjjjjjjjjJp
.PPPJJJJJJJJpp
""",
    # Jacket over a blouse, no tie.
    "blazer": """
.....sSSSs....
...jjwxxwwjj..
.JjjjjwxwWjjuj
JjjjjjjwWjjjuv
JjjjjjjJwJjjuv
JjjjjjjjJjjjuv
JjjjjjjjjjjjuJ
JjjjjjjjjyjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjyjjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
.JjjjjjjjjjjjJ
.JJjjjjjjjjjJJ
..JJJJJJJJJJJ.
..............
""",
    # Fitted jacket with a waist (women).
    "blazer_f": """
.....sSSSs....
...jjwxxwwjj..
.JjjjjwxwWjjuj
JjjjjjjwWjjjuv
JjjjjjjJwJjjuv
JjjjjjjjJjjjuv
.JjjjjjjjjjjuJ
.JjjjjjjjyjjuJ
..JjjjjjjjjjJ.
..JjjjjjjyjjJ.
..JjjjjjjjjjJ.
.JjjjjjjjjjjuJ
.JjjjjjjjjjjjJ
JJjjjjjjjjjjjJ
.JJJJJJJJJJJJ.
..............
""",
    # Black blazer open on a white shirt, no tie (Roberto at 32x48).
    "open": """
.....sSSSs....
...jjwxxxwjj..
.JjjjjwxxxWjuj
JjjjjjwxxxWjuv
JjjjjjjwxxWjuv
JjjjjjjwxxWjuv
JjjjjjjJwxWjuv
JjjjjjjjwxWjuv
JjjjjjjjwxWjuJ
JjjjjjjjwxWjuJ
JjjjjjjJwWJjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
PJjjjjjjjjjjjJ
PPJJjjjjjjjjJp
.PPPJJJJJJJJpp
""",
    # Shirt with lanyard and badge (Angelo). Garment = the shirt color.
    "shirt": """
.....sSSSs....
...jjjuSSujj..
.JjjrjjuujrjuJ
JjjjjrjjjrjjuJ
JjjjjjrjrjjjuJ
JjjjjjjrjjjjuJ
JjjjjjDDDjjjuJ
JjjjjjDrDjjjuJ
JjjjjjDDDjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
PPPPPPPPPPPPPP
PPPPPPPPyPPPPp
.PPPPPPPPPPPpp
""",
    # Sweater / turtleneck.
    "sweater": """
....JjjjjuJ...
...Jjjjjjjuj..
.JjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
JJJjjjjjjjjjJJ
PPJJJJJJJJJJJp
.PPPPPPPPPPPpp
""",
    # Hoodie with pocket and strings.
    "hoodie": """
.....JjjjJ....
...JjjWjWjuj..
.JjjjjjWjWjjuJ
JjjjjjjWjWjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjJJJJJJjuJ
JjjjjJjjjjJjuJ
JjjjjJjjjjJjuJ
JjjjjjJJJJjjuJ
JJjjjjjjjjjjuJ
JJJJJJJJJJJJJJ
PPPPPPPPPPPPPp
.PPPPPPPPPPPpp
""",
    # Leather jacket open on a dark t-shirt.
    "leather": """
.....sSSSs....
...jjWWWWWjj..
.JjjjWWWWWjjuv
JjjjjjWWWWjjuv
JjjjjjWWWWjjuv
JjjjjjWWWWjjuv
JjjjjjjWWWjjuv
JjjjjjjWWjjjuv
JjjjjjjjWjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
PJjjjjjjjjjjjJ
PPJJJJJJJJJJJp
.PPPPPPPPPPPpp
""",
    # Casual work shirt, buttoned (the garage founder).
    "work": """
.....sSSSs....
...jjuSSujj...
.JjjjjuWujjjuJ
JjjjjjjWjjjjuJ
JjjjjjjyjjjjuJ
JjjJJjjWjjjjuJ
JjjjjjjyjjjjuJ
JjjjjjjWjjjjuJ
JjjjjjjyjjjjuJ
JjjjjjjWjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
PPPPPPPPPPPPPP
PPPPPPPPyPPPPp
.PPPPPPPPPPPpp
""",
    # Uniform with gold buttons and stripes (the admiral).
    "uniform": """
.....sSSSs....
...jjwxxwwjj..
.JjjjjwxwWjjuj
JyyjjjjwWjjjuv
JjjjjjjJjJjjuv
JjjjjjyjjyjjuJ
JjjjjjjjjjjjuJ
JjjjjjyjjyjjuJ
JjjjjjjjjjjjuJ
JjjjjjyjjyjjuJ
JjjjjjjjjjjjuJ
JJjjjjjjjjjjuJ
.JjjjjjjjjjjjJ
.JJjjjjjjjjjJJ
..JJJJJJJJJJJ.
..............
""",
    # High-necked 19th-century dress bodice with a lace collar.
    "dress": """
.....wxxxw....
...jjjwxwjjj..
.JjjjjjwjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjyjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjyjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjyjjjjuJ
JJjjjjjjjjjjuJ
.JjjjjjjjjjjJ.
.JJjjjjjjjjjJ.
..JJjjjjjjJJ..
..JjjjjjjjjjJ.
.JjjjjjjjjjjjJ
.JjjjjjjjjjjuJ
""",
}

# Back of the torso (ladder view), 14x16.
TORSO_BACK = """
.....sSSSs....
...jjjjjjjjj..
.JjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjjjjjjuJ
JjjjjjjJjjjjuJ
JjjjjjjJjjjjuJ
JjjjjjjJjjjjuJ
JjjjjjjJjjjjuJ
JJjjjjjJjjjjuJ
PJjjjjjJjjjjjJ
PPJJjjJ.JjjjJp
.PPPJJ...JJJpp
"""

# Pencil skirt to the knee (from the hip line), at (TORSO_X - 1, 29).
SKIRT = """
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
.JjjjjjjjjjjjjuJ
.JjjjjjjjjjjjjuJ
.JjjjjjjjjjjjjuJ
.JjjjjjjjjjjjjuJ
.JjjjjjjjjjjjjuJ
..JJJJJJJJJJJJJ.
"""
# Long dress skirt down to the ankles (the first programmer).
SKIRT_LONG = """
.PPPPPPPPPPPPPp.
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JjjjjjjjjjjjjjuJ
JJjjjjjjjjjjjjuJ
.JJJJJJJJJJJJJJ.
"""

# --- Shoes and props -----------------------------------------------------------
# Shoes facing right; the ankle anchor is at column 2, row 0.
SHOE = {
    "flat": """
.bbbb...
bbbbBBb.
bbbbbbnb
""",
    "toe": """
.bbb.
bbbbb
.bbBb
..bbn
""",
}

PROPS = {
    # Briefcase: dark leather, Radicle-red band, gold clasp. Handle anchor at (3, 0).
    "briefcase": ("""
..cCCc..
..c..c..
cCCCCCCc
CKkkkkkC
CkkkkkkC
rRRRRRRr
CkkYykkC
CkkkkkkC
cCCCCCCc
""", 3, 0),
    # A spreadsheet printout. Anchor (1, 1).
    "sheet": ("""
ddddddd
dDfDfDd
dDDDDDd
dDfDfDd
dDDDDDd
dDfDfDd
ddddddd
""", 1, 1),
}


# --- Heroic body plan (late-80s coin-op proportions, ~4.5 heads) -----------------
# A smaller head with a stronger jaw, a V-shaped torso with broad shoulders and longer
# legs, in the same 32x48 frame. Used by figures.BODIES["heroic"].
HERO_FACE_X, HERO_FACE_Y = 12, 3
HERO_FACE = """
...SSSSSS..
..SSSSSSSl.
.SSSSSSSSll
.sSSSSSSShl
sSSSSSSoeSe
sSSlsSSSSSl
sSSlsSSSSSL
.sSSSSSSmm.
..sSSSSSSS.
...ssSSSs..
"""

# Character faces for the heroic head (same 11x10 box, light from the right, 3/4 view
# facing right). Brows in the hair colour over two dark pupils (no eye white: at this
# size it read as "a white stripe in front of the eyes"), the ear on the back side,
# the light only on cheekbone and nose, a shadow under the nose, the mouth, a drawn jaw. Play-tested: "the faces could be more refined and
# characteristic".
HERO_FACES = {
    # Men: square jaw, straight brows.
    "square": """
...SSSSSS..
..SSSSSSSS.
.SSSSSSSSSl
.sSSShhShhS
sSSSSSeSSeS
ssSSSSSSSlS
sSlsSSSSSSl
.sSSSSSSss.
.sSSSSSmmS.
..ssSSSSSs.
""",
    # Women: rounder cheek and chin, finer brows, red lips.
    "soft": """
...SSSSSS..
..SSSSSSSS.
.SSSSSSSSSl
.sSSSShhShS
sSSSSSeSSeS
ssSSSSSSSlS
sSlsSSSSSlS
.sSSSSSSsS.
..sSSSSmmS.
...ssSSSs..
""",
    # Seniority: heavier brows and expression lines.
    "old": """
...SSSSSS..
..SSSSSSSS.
.SSSSSSSSSl
.sSSShhhhhS
sSSSSSeSSeS
ssSSSsSSSlS
sSlsSsSSSSl
.sSSSsSSss.
.sSSSSsmmS.
..ssSSSSSs.
""",
}
HERO_FACES["default"] = HERO_FACE

HERO_HAIR = {
    # Short, side-parted, swept back: a sharper silhouette than "short".
    "short": ("""
...hhhhhh..
.hhHHHHHHh.
hHHHiiIIHHh
hHHHHiiHhhh
hHHHhh...h.
hHHh.......
hHh........
hh.........
""", 0, -2),
}

# Suit with broad shoulders tapering to the waist (16 wide, rows 15-28).
HERO_TORSO_X, HERO_TORSO_Y = 8, 14
HERO_TORSO = {
    "suit": """
......sSSs......
...jjjwxwtwjjj..
..JjjjjwxtTjjjuv
.JjjjjjjWttjjjuv
.JjjjjjjjtTjjjuv
.JjjjjjJjTtJjjuv
..JjjjjjJjtJjjuv
..JjjjjjjJjjjuv.
..JjjjjjjjyjjuJ.
..JjjjjjjjjjjuJ.
..JjjjjjjjyjjuJ.
..JJjjjjjjjjjuJ.
..PJJjjjjjjjjJp.
..PPPJJJJJJJJpp.
""",
}

HERO_TORSO["blazer_f"] = """
......sSSs......
...jjjwxxwjjj...
..JjjjjwxwWjjju.
.JjjjjjjwWjRrjuv
.JjjjjjjJwJrjjuv
.JjjjjjjjJjjjjuv
..JjjjjjjjjjjuJ.
..JjjjjjjjyjjuJ.
...JjjjjjjjjjJ..
...JjjjjjjyjjJ..
...JjjjjjjjjjJ..
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjjJ.
..JJJJJJJJJJJJJ.
"""

# Pencil skirt above the knee, from the heroic hip line, at (HERO_TORSO_X, 26).
HERO_SKIRT = """
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
..JjjjjjjjjjjuJ.
...JJJJJJJJJJJ..
"""

HERO_HAIR["tied"] = ("""
...hhhhhh..
.hhHHHHHHh.
hHHHiiIiHHh
hHHHHHHHhhh
hHHHHhh..h.
hHHHh......
hHHh.......
hHh........
hh.........
""", 0, -2)

# Ponytail and bun over the heroic head: same art, offsets for the smaller face.
HERO_HAIR_EXTRA = {
    "ponytail": (HAIR_EXTRA["ponytail"][0], -4, 0),
    "bun": (HAIR_EXTRA["bun"][0], -3, -4),   # at the back of the head, so it shows
}

HERO_TORSO_BACK = """
......sSSs......
...jjjjjjjjjjj..
..JjjjjjjjjjjjuJ
.JjjjjjjjjjjjjuJ
.JjjjjjjjjjjjjuJ
.JjjjjjjjjjjjjuJ
..JjjjjjjjjjjjJ.
.JjjjjjjJjjjjuJ.
..JjjjjjJjjjjuJ.
..JjjjjjJjjjjuJ.
..JjjjjjJjjjjuJ.
..JJjjjjJjjjjuJ.
..PJJjjJ.JjjjJp.
..PPPJJ...JJJpp.
"""

HERO_HEAD_BACK = """
...hhhhhh..
.hhHHHHHHh.
hHHHHiiHHHh
hHHHHHHHHHh
hHHHHHHHHHh
hHHHHHHHHHh
.hHHHHHHHh.
.sSHHHHHSs.
..sSSSSSs..
"""

HERO_HAIR["bob"] = ("""
...hhhhhh..
.hhHHHHHHh.
hHHHiiIIHHh
hHHHHiiHHHh
hHHHHHHHhhh
hHHHHh..h..
hHHHh......
hHHHh......
hHHHh......
hHHh.......
.hh........
""", 0, -2)

HERO_HAIR["long"] = ("""
...hhhhhh..
.hhHHHHHHh.
hHHHiiIIHHh
hHHHHiiHHHh
hHHHHHhhh..
hHHHHh.....
hHHHHh.....
hHHHHh.....
hHHHHh.....
hHHHHh.....
hHHHHh.....
hHHHh......
hHHHh......
.hhh.......
""", -1, -2)

# Thin rectangular frames over the heroic face (top bar on the brow, rims at the eyes).
HERO_GLASSES = {
    # Just the temple and the bridge, the eyes show: light lenses read as a white stripe,
    # full frames as sunglasses at this size.
    "square": ("""
....g..g...
""", 0, 4),
    # Gold monocle on the eye facing the light, with its chain.
    "monocle": ("""
.........yYy
.........y.Y
.........yYy
..........y.
..........y.
""", 0, 3),
}

# Clipboard (the Micromanager), held by its clip. Anchor (3, 0).
PROPS["clipboard"] = ("""
..cCCc.
kkkkkkk
kwwwwwk
kwWWWwk
kwwwwwk
kwWWwwk
kwwwwwk
kwWWWwk
kwwwwwk
kkkkkkk
""", 3, 0)

# Giant spreadsheet printout (the Excel keeper's shield), held at its center.
PROPS["sheet_big"] = ("""
ddddddddd
dDDDDDDDd
dDfDfDfDd
dDDDDDDDd
dDfDfDfDd
dDDDDDDDd
dDfDfDfDd
dDDDDDDDd
dDfDfDfDd
dDDDDDDDd
ddddddddd
""", 4, 5)


# A stack of punch cards (the Legacy keeper's shield): beige cards, punched holes,
# the cut corner. Same size and anchor as sheet_big.
PROPS["punch_cards"] = ("""
.dddddddd
dDDDDDDDd
dDfDDfDDd
dDDfDDDfd
dfDDDfDDd
dDDDfDDfd
dDfDDDfDd
dDDDDfDDd
dfDfDDDfd
dDDDDDDDd
ddddddddd
""", 4, 5)

# Hats, drawn over the hair (heroic head, 11 px wide). Top hat: crown lit from the
# right, accent band, wide brim.
HERO_HATS = {
    "top": ("""
...ccccccc...
..cCCCCCkKc..
..cCCCCCkKc..
..crrrrrrRc..
ccccccccccccc
.cCCCCCCCkkc.
""", -1, -3),
}

# A straight back (play-tested: "they look hunchbacked when they walk"): below the
# shoulders no torso row may stick out behind the shoulder line, or the profile bulges
# behind the neck. Clips the back edge to the first column of the shoulder row (row 2).
def straighten_back(text):
    rows = text.strip("\n").split("\n")
    edge = next(i for i, ch in enumerate(rows[2]) if ch != ".")
    out = rows[:3]
    for r in rows[3:]:
        first = next((i for i, ch in enumerate(r) if ch != "."), len(r))
        if first < edge:
            r = "." * edge + r[edge:]
            if r[edge] not in ".PpJ":
                r = r[:edge] + "J" + r[edge + 1:]
        out.append(r)
    return "\n" + "\n".join(out) + "\n"


# --- Heroic versions of the other parts (the Silicon Valley icons, the dummy) -----------
def heroize_torso(text):
    """Classic torso (14x16) -> heroic (16x14): drop two plain middle rows (shorter
    torso, longer legs), widen the shoulder rows by one pixel a side (the V); the
    waist keeps the classic width."""
    rows = [r.ljust(14, ".") for r in text.strip("\n").split("\n")]
    rows = [r for i, r in enumerate(rows) if i not in (7, 11)]
    out = []
    for i, r in enumerate(rows):
        if 2 <= i <= 6:
            # One more pixel of cloth inside each edge (the edge itself stays one pixel).
            r = (r[0] + r[1] + r[1:]) if r[0] != "." else ("." + r)
            r = (r[:-1] + r[-2] + r[-1]) if r[-1] != "." else (r + ".")
            out.append(r)
        else:
            out.append("." + r + ".")
    return "\n".join(out)


for _name in ("sweater", "hoodie", "leather", "work", "uniform", "dress", "blazer"):
    HERO_TORSO.setdefault(_name, heroize_torso(TORSO[_name]))

HERO_HAIR["hood"] = ("""
...JJJJJJJ...
.JJjjjjjjjJJ.
JjjjhhhhhhjuJ
JjjhHHiiHHhJ.
JjjhHHHHhh...
JjjhHHh......
Jjjuh........
Jjju.........
Jjju.........
JJjj.........
""", -1, -2)

HERO_HAIR["messy"] = ("""
..h.hhhhh.h
.hhHHHHHHhh
.hHHiiHiiHh
hHHHiIIiHHh
hHHHHHiHhhh
hHHHhh.h...
hHHh.......
hHh........
hh.........
""", 0, -2)

HERO_BEARD = {
    # Short full beard with moustache; the lips stay visible.
    "full": ("""
...........
...........
...........
...........
...........
...h.......
...hh...hh.
...hHHHH..h
...hHHHHHHh
....hhhhhh.
""", 0, 0),
    # Long full beard (the garage founder), down on the chest.
    "long": ("""
...........
...........
...........
...........
...........
...h.......
...hh...hh.
...hHHHH..h
...hHHHHHHh
...hHHiHHHh
...hHHHHHh.
....hHHHh..
.....hhh...
""", 0, 0),
}

HERO_GLASSES["round"] = ("""
.......g..g
......gGegG
.......g..g
""", 0, 3)
HERO_GLASSES["big"] = ("""
.....gggggg
.....gGGgGG
.....gGGgGG
""", 0, 3)

# Long dress skirt to the ankles (the first programmer), from the heroic hip line.
HERO_SKIRT_LONG = "\n".join(["..PPPPPPPPPPPp.."] + [".JjjjjjjjjjjjjuJ"] * 16 + [".JJJJJJJJJJJJJJ."])


for _name in list(HERO_TORSO):
    HERO_TORSO[_name] = straighten_back(HERO_TORSO[_name])
