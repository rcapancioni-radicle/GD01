"""The two bosses, Angelo and Roberto, drawn natively at 64x96 (double detail).

The head and torso volumes are shaded shapes; the features that make them
recognizable (eyes, brows, nose, ear, mouth, glasses, collar, lanyard, badge) are
hand-drawn grids on top.
Angelo: a light goatee, dark receding hair with a tuft in the middle, a thin
nose; an open grey hoodie with the sleeves pushed up, a white t-shirt with the
Radicle roots, the red lanyard with the badge, jeans and sneakers.
Roberto: round head, receding temples, grey hair short on top and shaved on the
sides, a thin beard along the jaw joined to a small goatee, a confident grin, thin black glasses (worn in
the tell and the swing, hooked on the shirt otherwise); a "spezzato": navy blazer
with a Radicle-red pocket square, light-blue shirt, taupe trousers, brown shoes.
"""
import math

from canvas import Canvas, LIGHT_DIR

W, H = 64, 96
HEAD_X, HEAD_Y = 20, 3      # top-left of the 26x26 head box
TORSO_X, TORSO_Y = 17, 30   # top-left of the 30x32 torso box


def noise(x, y, n):
    """Deterministic scatter in [0, n)."""
    return ((x * 73856093) ^ (y * 19349663) ^ 0x5F3759DF) % n


def shade(nx, ny, top=3):
    s = nx * LIGHT_DIR[0] + ny * LIGHT_DIR[1]
    if s < -0.5:
        return 0
    if s > 0.72 and top >= 3:
        return 3
    if s > 0.35:
        return 2
    return 1


# --- Head ------------------------------------------------------------------------
def head_mask(x, y):
    """Round skull plus a jaw narrowing to the chin (box 26x26, facing right)."""
    px, py = x + 0.5, y + 0.5
    skull = ((px - 12.5) / 11.5) ** 2 + ((py - 11.5) / 11.0) ** 2 <= 1.0
    jaw = False
    if 11 <= py <= 25.5:
        t = (py - 11) / 14.5
        left = 2.5 + 7.5 * t * t
        right = 24.0 - 3.0 * t * t
        jaw = left <= px <= right
    return skull or jaw


def head_normal(x, y):
    px, py = x + 0.5, y + 0.5
    return (px - 13.5) / 11.5, (py - 12.0) / 12.5


FEATURES = """
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..........................
...............eeee...ee..
..............e.......e...
.............ooeee...oe...
..............oee.........
......ssS...........l.....
.....sSlSs..........lL....
.....slsSs..........Sl....
......sSs..........ssl....
......s...........sss.....
..........................
..................mmmm....
...................sss....
..........................
..........................
..........................
..........................
..........................
"""
# Angelo: dark marked brows, a calm closed smile, the eyes narrowed.
FEATURES_ANGELO = """
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..............hhhhh...hh..
..............seeees..ee..
.............soeeooo.oe...
..............oeeo...e....
......ssS.....ssss...l....
.....sSlSs...........l....
.....slsSs...........l....
......sSs...........ss....
......s...................
.................m....m...
..................mmmm....
...................sss....
..........................
..........................
..........................
..........................
..........................
"""
# Roberto: a confident grin (teeth showing), the eyes narrowed by the smile.
FEATURES_ROBERTO = """
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..........................
..............hhhhh...hh..
..............seeees..ee..
.............soeeooo.oe...
..............oeeo...e....
......ssS.....ssss..l.....
.....sSlSs..........lL....
.....slsSs..........Sl....
......sSs..........ssl....
......s...........sss.....
.................m....m...
..................oooo....
..................mmmm....
..........................
..........................
..........................
..........................
..........................
"""
# Angelo: a thin, straight nose (one column out of the head box).
NOSE_THIN = [(24, 13, ("skin", 2)), (24, 14, ("skin", 1)), (24, 15, ("skin", 1)), (24, 16, ("skin", 0))]
# The nose tip sticks out of the head box: drawn separately at x 24-25.
NOSE = [(24, 12, ("skin", 2)), (24, 13, ("skin", 2)), (25, 13, ("skin", 1)), (24, 14, ("skin", 1)),
        (25, 14, ("skin", 2)), (24, 15, ("skin", 1)), (25, 15, ("skin", 0)), (24, 16, ("skin", 0))]

GLASSES = """
............gggggggg.gggg.
............gGG.G..gggG..g
.........ggggG.....g.gG..g
............g......g.g...g
............gggggggg.gggg.
"""


def hair_roberto(x, y):
    """Grey hair on a round skull, receding at the temples: short on top, shaved on
    the sides and the back (returns "shaved" there: the skin shows through)."""
    px, py = x + 0.5, y + 0.5
    inside = ((px - 12.5) / 12.3) ** 2 + ((py - 11.0) / 11.8) ** 2 <= 1.0
    if not inside:
        return False
    if px < 11.0:
        line = 4.0
    elif px < 15.5:
        line = 3.6
    else:
        line = 3.6 - (px - 15.5) * 1.0       # the temple recedes toward the front
    if py < line and py < 4.5:
        return "top"
    side = 8.5 <= px < 13.0 and py < 5.0 + (13.0 - px) * 1.4
    sideburn = 9.5 <= px < 11.0 and py < 12.5
    back = (px < 8.5 and py < 13.0) or (px < 5.0 and py < 16.0)
    return "shaved" if side or sideburn or back else False


def hair_receding(x, y):
    """Dark straight hair, very receding: a wide forehead, bare temples, hair on the
    crown and the sides, and the tuft left in the middle, forward on the forehead."""
    px, py = x + 0.5, y + 0.5
    inside = ((px - 12.5) / 12.0) ** 2 + ((py - 11.0) / 11.6) ** 2 <= 1.0
    if not inside:
        return False
    crown = px < 13.5 and py < 2.5 + (13.5 - px) * 0.3
    tuft = 12.5 <= px < 18.5 and py < 5.6 - abs(px - 15.2) * 0.8
    side = 8.0 <= px < 12.5 and py < 3.0 + (12.5 - px) * 1.9      # down to the sideburn
    sideburn = 9.5 <= px < 11.0 and py < 12.5
    back = (px < 8.0 and py < 13.0) or (px < 5.0 and py < 15.5)
    return crown or tuft or side or sideburn or back


# Goatees, hand-drawn (26 wide, drawn from row 20 of the head box, under the lips).
GOATEE_ROBERTO = """
...................aa.....
..................aAAa....
..................aZAa....
..................aAAa....
...................aa.....
"""
GOATEE_ANGELO = """
...................aa.....
..................aAAa....
..................aZAa....
..................aAAa....
...................aa.....
"""


def chinstrap(x, y):
    """Roberto: a thin beard along the jaw, one line from the sideburns to the chin
    (the cheeks shaved)."""
    px, py = x + 0.5, y + 0.5
    if not head_mask(x, y) or py < 12.0:
        return False
    if 9.5 <= px < 11.0 and py < 15.5:
        return True                                          # down from the sideburn
    if px < 9.5:
        return False                                         # the ear and the neck stay clear
    if px > 20.5 and py < 23.0:
        return False                                         # the front of the face stays shaved
    edge = not head_mask(x, y + 1) or not head_mask(x - 1, y + 1) or not head_mask(x, y + 2)
    return edge and py > 14.0


def draw_head(cv, x0, y0, spec, glasses):
    for y in range(26):
        for x in range(26):
            if head_mask(x, y):
                nx, ny = head_normal(x, y)
                # Soft modelling on the face: only the back edge goes into shadow.
                cv.put(x0 + x, y0 + y, ("skin", shade(nx * 0.9, ny * 0.35)))
    for x, y, v in spec.get("nose", NOSE):
        cv.put(x0 + x, y0 + y, v)
    features = spec.get("features", FEATURES)
    cv.stamp(features, x0, y0)
    if spec.get("chinstrap"):
        for y in range(26):
            for x in range(26):
                if chinstrap(x, y):
                    cv.put(x0 + x, y0 + y, ("beard", 0 if noise(x, y, 3) == 0 else 1))
    if spec.get("goatee"):
        cv.stamp(spec["goatee"], x0, y0 + 20)
    hair = spec["hair"]
    for y in range(-2, 26):
        for x in range(-1, 27):
            tone = hair(x, y)
            if not tone:
                continue
            nx, ny = head_normal(x, y)
            lvl = shade(nx, ny)
            if tone == "shaved":
                # Buzzed: a fine, even texture of short hairs (lighter than the top).
                buzz = 2 if (x + y) % 2 == 0 else 1
                cv.put(x0 + x, y0 + y, ("hair", buzz if lvl > 0 else 1))
                continue
            if spec.get("hair_strands", True) and lvl == 1 and noise(x, y, 5) == 0:
                lvl = 2                      # strands (short cut); straight hair has none
            cv.put(x0 + x, y0 + y, ("hair", lvl))
    if glasses:
        cv.stamp(GLASSES, x0, y0 + 9)


# --- Torso -----------------------------------------------------------------------
def torso_half_width(y):
    """Heroic V: broad round shoulders (36 px, ~1.4 heads) tapering to the waist."""
    if y < 6:
        return (8.0, 11.0, 13.5, 15.5, 17.0, 17.8)[y]      # trapezius sloping to the shoulder
    if y < 8:
        return 18.0
    return max(12.5, 18.0 - (y - 8) * 0.38)


def torso_extent(y):
    """Left/right x of the torso (box 30 wide, centered on 14.5) at row y."""
    w = torso_half_width(y)
    return int(round(14.5 - w)), int(round(14.5 + w - 1))


def draw_torso(cv, x0, y0, detail, family="coat", rows=30):
    for y in range(rows):
        l, r = torso_extent(y)
        for x in range(l, r + 1):
            u = (x - 14.5) / torso_half_width(y)
            ny = -0.5 if y < 4 else 0.0
            lvl = shade(u, ny)
            if y >= rows - 2:
                lvl = max(0, lvl - 1)
            cv.put(x0 + x, y0 + y, (family, lvl))
    cv.stamp(detail, x0, y0)


# Roberto: "spezzato": navy blazer with a Radicle-red pocket square, light-blue
# shirt open at the neck, taupe trousers; the glasses hooked on the shirt when not
# worn (HOOKED).
ROBERTO_TORSO = """
...........sSSSSSs............
.........wxxSSSSSxw...........
.......Jjwxxxlxxxxxwjj........
......JjjjwxxxxxxxxWjjuJ......
.....Jjjjjjwxxxxxxxxjjuv......
....JjjjjjjjwxxxxxWJjjuv......
....JjjjjjjjjwxxxxWJjjuv......
....JjjjjjjjjJwxxxWRrjuv......
....JjjjjjjjjJwxxxWrjjuv......
....JjjjjjjjjjJwxxJJJJuv......
....JjjjjjjjjjJwxxWjjjuv......
....JjjjjjjjjjjJwxWjjjuv......
....JjjjjjjjjjjJwxWjjjuv......
....JjjjjjjjjjjjJwWjjjuv......
....JjjjjjjjjjjjJwWjjjuv......
....JjjjjjjjjjjjJJjjjjuv......
....JjjjjjjjjjjjjjgjjjuJ......
....JjjjjjjjjjjjjjjjjjuJ......
....JjjjjjjjjjjjjjjjjjuJ......
....JjjjjjjjjjjjjjgjjjuJ......
....JjjjjjjjjjjjjjjjjjuJ......
....JjjjjjjjjjjjjjjjjjuJ......
....JjjjjjjjjjjjjjjjjjuJ......
....JjjjjjjjjjjjjjjjjjuJ......
....JjjjjjjjjjjjjjgjjjuJ......
....JjjjjjjjjjjjjjjjjjuJ......
....JjjjjjjjjjjjjJjjjjuJ......
....JjjjjjjjjjjjJPJjjjuJ......
....JjjjjjjjjjjJPpPJjjuJ......
....JjjjjjjjjjJPPppPJjuJ......
....JJjjjjjjjJPPPPppPJuJ......
.....JJJJJJJJPPPPPPppPJJ......
"""
HOOKED = """
gggggg
gG.gGg
.g..g.
"""

# Angelo: grey melange hoodie, open on a white t-shirt with the Radicle roots,
# the red lanyard with the badge, jeans.
ANGELO_TORSO = """
...........sSSSSSs............
.........JjjSSSSSjjJ..........
........JjjrwxxxxxrjjJ........
.......JjjjJrwxxxrWJjjjJ......
......JjjjjJwrxxrxWJjjjjJ.....
.....JjjjjjJxwrrxxWJjjjjuJ....
.....JjjjjjJwxwrxxWJjjjjuJ....
.....JjjjjxJwxxrxxWJxjjjuJ....
.....JjjjjxJwxgggxWJxjjjuJ....
.....JjjjjxJwxgrgxWJxjjjuJ....
.....JjjjjjJwxgDgxWJjjjjuJ....
.....JjjjjjJwxgggxWJjjjjuJ....
.....JjjjjjJwxxxxxWJjjjjuJ....
.....JjjjjjJwxxxxxWJjjjjuJ....
.....JjjjjjJwxxRxxWJjjjjuJ....
.....JjjjjjJwxxrxxWJjjjjuJ....
.....JjjjjjJwxrRrxWJjjjjuJ....
.....JjjjjjJwrxrxrWJjjjjuJ....
.....JjjjjjJwrxxxrWJjjjjuJ....
.....JjjjjjJwxxxxxWJjjjjuJ....
.....JJjJjJJwxxxxxWJJjJjJJ....
.....JjJjJjJJJJJJJJJjJjJjJ....
.....PPPPPPPPPPPPPPPPPPPPP....
.....PPPPPPPPpPPPPPPPPPPPp....
.....PPPPPPPPpPPPPPPPPPPpp....
"""

SHOE2X = """
..bbbbbbb.......
.bbbbbbbbbb.....
bbbbbbbbbBBBbb..
bbbbbbbbbbbBBnb.
bbbbbbbbbbbbbbnb
.bbbbbbbbbbbbbb.
"""


# --- Poses (64x96): joints at double scale ------------------------------------------
# Heroic body: the arms hang from the ends of the broad shoulders, guard stance.
def pose(dy=0, head_dx=0, back_arm=((14, 49), (16, 59)), front_arm=((50, 48), (52, 58)),
         back_leg=((24, 74), (21, 88)), front_leg=((41, 73), (44, 88)), tint=None, point=False, prop=None):
    return dict(dy=dy, head_dx=head_dx, back_arm=back_arm, front_arm=front_arm, back_leg=back_leg,
                front_leg=front_leg, tint=tint, point=point, prop=prop)


POSES = {
    "idle0": pose(),
    "idle1": pose(dy=1, back_arm=((14, 50), (16, 60)), front_arm=((50, 49), (52, 59))),
    # The tell: pointing at the player (glasses on).
    "tell": pose(front_arm=((55, 38), (60, 29)), back_arm=((14, 49), (18, 57)), point=True),
    # The swing: arm thrown forward (volleys, the handshake...).
    "swing": pose(dy=2, head_dx=2, back_arm=((12, 45), (7, 53)), front_arm=((55, 39), (62, 39)),
                  back_leg=((22, 75), (14, 88)), front_leg=((45, 72), (49, 88))),
    "hurt": pose(dy=2, head_dx=-3, back_arm=((12, 44), (9, 34)), front_arm=((51, 44), (55, 34)),
                 back_leg=((24, 75), (19, 88)), front_leg=((40, 75), (43, 88)), tint="#FF9A3C"),
    # Both arms up: summoning a rain (node_modules, invoices), the DEPLOY countdown.
    "cast": pose(back_arm=((13, 27), (17, 17)), front_arm=((51, 26), (48, 15)),
                 back_leg=((23, 74), (17, 88)), front_leg=((42, 74), (47, 88))),
    # Fists down in front, knees bent: DROP TABLE, the DEPLOY shockwave.
    "slam": pose(dy=4, head_dx=2, back_arm=((16, 52), (24, 62)), front_arm=((52, 50), (55, 64)),
                 back_leg=((20, 76), (15, 88)), front_leg=((46, 74), (49, 88))),
    # Both hands forward, beckoning: "la logica sta nel DB" (the pull).
    "pull": pose(head_dx=-1, back_arm=((30, 46), (44, 44)), front_arm=((52, 44), (58, 38)),
                 back_leg=((22, 74), (18, 88)), front_leg=((40, 74), (42, 88))),
    # The partner's own pose (laptop hotfix / business lunch): prop at the front hand.
    "special": pose(dy=1, back_arm=((20, 50), (38, 52)), front_arm=((50, 46), (46, 40)), prop="special"),
    # Beaten: the hand offered (handshake).
    "offer": pose(head_dx=1, front_arm=((52, 50), (60, 52)), back_arm=((14, 49), (16, 59))),
}
BOSS_POSES = ["idle0", "idle1", "tell", "swing", "hurt", "cast", "slam", "pull", "special", "offer"]
SHOULDER_B, SHOULDER_F = (16.5, 36.5), (47.5, 36.5)
HIP_B, HIP_F = (26.0, 58.0), (38.0, 58.0)

# Props for the "special" pose, anchored at the front hand (grid, dx, dy).
LAPTOP = ("""
gggggggggggggggg..
gGGGGGGGGGGGGGGg..
gGeeeeeeGeeeeGGg..
gGGGGGGGGGGGGGGg..
gGeeeGeeeeeeGGGg..
gGGGGGGGGGGGGGGg..
gGeeeeeeeeGeeeGg..
gGGGGGGGGGGGGGGg..
gggggggggggggggg..
.gWWWWWWWWWWWWWWg.
..gWWWWWWWWWWWWWWg
...gggggggggggggg.
""", -16, 0)
# A slice of pizza raised to the mouth, tip up ("paper": crust; "gold": cheese;
# "paper" 2: salami, orange rather than the brand red).
PIZZA = ("""
....y....
...yYy...
...YfY...
..yYYYy..
..YYYfY..
.yYfYYYy.
.YYYYYYY.
yYYYYfYYy
YYfYYYYYY
dDDDDDDDd
dDDDDDDDd
""", -4, -9)
# Roberto brings the slice to his mouth.
LUNCH_POSE = dict(dy=1, head_dx=0, back_arm=((14, 49), (16, 59)), front_arm=((52, 44), (45, 34)),
                  back_leg=((24, 74), (21, 88)), front_leg=((41, 73), (44, 88)), tint=None, point=False,
                  prop="special")


def draw_arm(cv, spec, shoulder, elbow, hand, shift, point=False):
    sleeve = spec.get("sleeve", "coat")
    forearm = spec.get("forearm", sleeve)
    cv.limb(shoulder, elbow, 4.8, sleeve, shift=shift, top=3)
    ex, ey = elbow
    hx, hy = hand
    d = max(math.hypot(hx - ex, hy - ey), 1e-6)
    wrist = (hx - (hx - ex) / d * 3.0, hy - (hy - ey) / d * 3.0)
    if forearm == "skin":
        # Rolled-up sleeve: a cuff band at the elbow, bare forearm.
        cv.limb(elbow, wrist, 3.6, "skin", shift=shift, top=2)
        cv.limb(elbow, elbow, 5.0, sleeve, shift=shift + 1, top=2)
    else:
        cv.limb(elbow, wrist, 4.3, forearm, shift=shift, top=3)
        cv.limb(wrist, wrist, 3.2, "shirt", shift=shift)       # shirt cuff
    cv.limb(hand, hand, 3.5, "skin", shift=shift, top=3)
    if point:
        tip = (hx + (hx - ex) / d * 5.0, hy + (hy - ey) / d * 5.0)
        cv.limb(hand, tip, 1.2, "skin", shift=shift)


def draw_leg(cv, hip, knee, ankle, shift):
    cv.limb(hip, knee, 6.0, "pants", shift=shift)
    cv.limb(knee, ankle, 5.0, "pants", shift=shift)
    cv.stamp(SHOE2X, int(round(ankle[0])) - 5, 90, shift=shift)


def compose(spec, name):
    fr = spec.get("poses", {}).get(name, POSES[name])
    cv = Canvas(W, H)
    dy = fr["dy"]
    sb = (SHOULDER_B[0], SHOULDER_B[1] + dy)
    sf = (SHOULDER_F[0], SHOULDER_F[1] + dy)
    shift_arm = lambda p: (p[0], p[1] + dy)  # noqa: E731
    draw_arm(cv, spec, sb, *(shift_arm(p) for p in fr["back_arm"]), shift=1)
    draw_leg(cv, (HIP_B[0], HIP_B[1] + dy), *fr["back_leg"], shift=1)
    draw_leg(cv, (HIP_F[0], HIP_F[1] + dy), *fr["front_leg"], shift=0)
    draw_torso(cv, TORSO_X, TORSO_Y + dy, spec["torso"], rows=spec.get("torso_rows", 30))
    wear = spec.get("glasses") == "always" or (spec.get("glasses") == "hooked" and name in ("tell", "swing"))
    if spec.get("glasses") == "hooked" and not wear:
        cv.stamp(HOOKED, TORSO_X + 12, TORSO_Y + dy + 5)
    draw_head(cv, HEAD_X + fr["head_dx"], HEAD_Y + dy, spec, wear)
    draw_arm(cv, spec, sf, *(shift_arm(p) for p in fr["front_arm"]), shift=0, point=fr["point"])
    if fr["prop"] == "special":
        art, pdx, pdy = spec["special_prop"]
        hx, hy = shift_arm(fr["front_arm"][1])
        cv.stamp(art, int(round(hx)) + pdx, int(round(hy)) + pdy)
    return cv, fr["tint"]


def ramp(*c):
    return list(c)


BOSSES = {
    "angelo": dict(
        out="assets/sprites/bosses/angelo.png", hair=hair_receding, goatee=GOATEE_ANGELO,
        features=FEATURES_ANGELO, nose=NOSE_THIN, hair_strands=False, torso=ANGELO_TORSO, torso_rows=25,
        forearm="skin", special_prop=LAPTOP,
        palette=dict(skin=ramp("#C48676", "#F0C2B0", "#FAD8CA", "#FFEEE8"), feature=["#241410"],
                     eye=["#F4F4F0"], lips=["#8E4A40"], hair=ramp("#120C08", "#241A14", "#382A20", "#4A382C"),
                     beard=ramp("#2A1E18", "#4A382C"),
                     coat=ramp("#3A404C", "#5A616E", "#7A8290", "#9CA4B2"), shirt=ramp("#B8C0CC", "#EEF2F6", "#FFFFFF"),
                     pants=ramp("#1E2E48", "#30486E", "#46628E"), shoes=ramp("#1A1A1E", "#3A3A44", "#E4E4E8"),
                     accent=ramp("#7E170F", "#AF2318"), paper=ramp("#AF2318", "#F2F4F6", "#3A4250"),
                     gold=ramp("#8A8A90", "#C8C8D0"), glass=ramp("#0C0C10", "#C4DCEE"))),
    "roberto": dict(
        out="assets/sprites/bosses/roberto.png", hair=hair_roberto, goatee=GOATEE_ROBERTO, chinstrap=True,
        features=FEATURES_ROBERTO, torso=ROBERTO_TORSO,
        torso_rows=32, glasses="hooked", special_prop=PIZZA, poses={"special": LUNCH_POSE},
        palette=dict(skin=ramp("#C4847A", "#EFC0B0", "#F9D6CA", "#FFEDE6"), feature=["#241410"],
                     eye=["#F4F4F0"], lips=["#8A4034"], hair=ramp("#2C2A2A", "#4C4A4A", "#727070", "#9C9A98"),
                     beard=ramp("#2A2622", "#46403A", "#6E6C6A", "#9A9896"),
                     coat=ramp("#121A2E", "#1E2C4C", "#30446E", "#4A6090"), shirt=ramp("#7E9CC0", "#BCD2EC", "#E6F0FA"),
                     pants=ramp("#5A5246", "#847A68", "#A89E8A"), shoes=ramp("#24160C", "#4A3020", "#7A5A40"),
                     accent=ramp("#7E170F", "#AF2318"), paper=ramp("#A86A30", "#D8A060", "#E06A2A"),
                     gold=ramp("#E8A830", "#FFD860"),
                     glass=ramp("#000000", "#C4DCEE"))),
}


def render(spec):
    frames = []
    for name in BOSS_POSES:
        cv, tint = compose(spec, name)
        cv.outline()
        frames.append(cv.to_rgba(spec["palette"], tint))
    return frames
