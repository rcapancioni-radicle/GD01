"""The two bosses, Angelo and Roberto, drawn natively at 64x96 (double detail).

The head and torso volumes are shaded shapes; the features that make them
recognizable (eyes, brows, nose, ear, mouth, glasses, collar, lanyard, badge) are
hand-drawn grids on top.
Angelo: a light goatee, dark receding hair with a tuft in the middle, a thin
nose; an open grey hoodie with the sleeves pushed up, a white t-shirt with the
Radicle roots, the red lanyard with the badge, jeans and sneakers.
Roberto: round head, receding temples, grey hair short on top and shaved on the
sides, only a trimmed goatee, a confident grin, thin black glasses (worn in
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
..............sssss...s...
.............sooeeo..oe...
..............ssss........
......ssS............l....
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
..............sssss...s...
.............sooeeo..oe...
..............ssss........
......ssS...........l.....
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


def goatee_angelo(x, y):
    """A light goatee on the chin, thinner than Roberto's (the rest shaved)."""
    px, py = x + 0.5, y + 0.5
    if not head_mask(x, y):
        return None
    if 18.0 <= px <= 22.0 and 21.5 <= py <= 25.5 and abs(px - 20.0) <= 2.0 - (py - 21.5) * 0.3:
        return "light" if noise(x, y, 4) else None
    return None


def beard_roberto(x, y):
    """Only a trimmed goatee on the chin (no moustache, cheeks and jaw shaved)."""
    px, py = x + 0.5, y + 0.5
    if not head_mask(x, y):
        return None
    if 17.5 <= px <= 22.5 and 21.0 <= py <= 25.5 and abs(px - 20.0) <= 2.5 - (py - 21.0) * 0.25:
        return "dark"
    return None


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
    beard = spec.get("beard")
    if beard:
        for y in range(26):
            for x in range(26):
                tone = beard(x, y)
                if not tone:
                    continue
                nx, ny = head_normal(x, y)
                lvl = shade(nx, ny, top=2)
                r = noise(x, y, 7)
                if tone == "dark":
                    lvl = 0 if r < 4 else 1
                elif tone == "light":
                    lvl = 1
                elif tone == "sparse":
                    lvl = 3
                elif tone == "grey":
                    lvl = min(3, lvl + 1) if r != 1 else lvl
                elif r == 0:                     # salt and pepper
                    lvl = min(3, lvl + 1)
                elif r == 1:
                    lvl = max(0, lvl - 1)
                cv.put(x0 + x, y0 + y, ("beard", lvl))
        # The mouth is drawn over the beard.
        cv.stamp("\n".join(row if 16 <= i <= 21 else "." * 26
                           for i, row in enumerate(features.strip("\n").split("\n"))), x0, y0)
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
def torso_extent(y):
    """Left/right x of the torso box (30 wide) at row y: round shoulders, straight flanks."""
    if y == 0:
        return 8, 21
    if y == 1:
        return 5, 24
    if y == 2:
        return 3, 26
    if y == 3:
        return 2, 27
    return 1, 28


def draw_torso(cv, x0, y0, detail, family="coat", rows=30):
    for y in range(rows):
        l, r = torso_extent(y)
        for x in range(l, r + 1):
            u = (x - 14.5) / 14.0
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
def pose(dy=0, head_dx=0, back_arm=((20, 50), (20, 60)), front_arm=((44, 50), (45, 60)),
         back_leg=((27, 74), (27, 88)), front_leg=((37, 74), (38, 88)), tint=None, point=False):
    return dict(dy=dy, head_dx=head_dx, back_arm=back_arm, front_arm=front_arm, back_leg=back_leg,
                front_leg=front_leg, tint=tint, point=point)


POSES = {
    "idle0": pose(),
    "idle1": pose(dy=1, back_arm=((20, 51), (20, 61)), front_arm=((44, 51), (45, 61))),
    # The tell: pointing at the player (glasses on).
    "tell": pose(front_arm=((50, 38), (57, 30)), back_arm=((19, 49), (22, 57)), point=True),
    # The swing: arm thrown forward (volleys, the handshake, DROP TABLE...).
    "swing": pose(dy=2, head_dx=2, back_arm=((16, 46), (12, 54)), front_arm=((50, 40), (58, 40)),
                  back_leg=((24, 74), (19, 88)), front_leg=((42, 73), (46, 88))),
    "hurt": pose(dy=2, head_dx=-2, back_arm=((16, 46), (15, 37)), front_arm=((46, 47), (43, 38)),
                 back_leg=((26, 74), (22, 88)), front_leg=((40, 74), (43, 88)), tint="#FF9A3C"),
}
BOSS_POSES = ["idle0", "idle1", "tell", "swing", "hurt"]
SHOULDER_B, SHOULDER_F = (22.0, 36.0), (42.0, 36.0)
HIP_B, HIP_F = (27.0, 58.0), (37.0, 58.0)


def draw_arm(cv, spec, shoulder, elbow, hand, shift, point=False):
    sleeve = spec.get("sleeve", "coat")
    forearm = spec.get("forearm", sleeve)
    cv.limb(shoulder, elbow, 4.4, sleeve, shift=shift, top=3)
    ex, ey = elbow
    hx, hy = hand
    d = max(math.hypot(hx - ex, hy - ey), 1e-6)
    wrist = (hx - (hx - ex) / d * 3.0, hy - (hy - ey) / d * 3.0)
    if forearm == "skin":
        # Rolled-up sleeve: a cuff band at the elbow, bare forearm.
        cv.limb(elbow, wrist, 3.3, "skin", shift=shift, top=2)
        cv.limb(elbow, elbow, 4.6, sleeve, shift=shift + 1, top=2)
    else:
        cv.limb(elbow, wrist, 4.0, forearm, shift=shift, top=3)
        cv.limb(wrist, wrist, 3.0, "shirt", shift=shift)       # shirt cuff
    cv.limb(hand, hand, 3.2, "skin", shift=shift, top=3)
    if point:
        tip = (hx + (hx - ex) / d * 5.0, hy + (hy - ey) / d * 5.0)
        cv.limb(hand, tip, 1.2, "skin", shift=shift)


def draw_leg(cv, hip, knee, ankle, shift):
    cv.limb(hip, knee, 5.6, "pants", shift=shift)
    cv.limb(knee, ankle, 4.8, "pants", shift=shift)
    cv.stamp(SHOE2X, int(round(ankle[0])) - 5, 90, shift=shift)


def compose(spec, name):
    fr = POSES[name]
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
    return cv, fr["tint"]


def ramp(*c):
    return list(c)


BOSSES = {
    "angelo": dict(
        out="assets/sprites/bosses/angelo.png", hair=hair_receding, beard=goatee_angelo,
        features=FEATURES_ANGELO, nose=NOSE_THIN, hair_strands=False, torso=ANGELO_TORSO, torso_rows=25,
        forearm="skin",
        palette=dict(skin=ramp("#B87C62", "#E6B294", "#F4CCB2", "#FCE2D0"), feature=["#241410"],
                     eye=["#F4F4F0"], lips=["#8E4A40"], hair=ramp("#120C08", "#241A14", "#382A20", "#4A382C"),
                     beard=ramp("#2A1E18", "#4A382C"),
                     coat=ramp("#3A404C", "#5A616E", "#7A8290", "#9CA4B2"), shirt=ramp("#B8C0CC", "#EEF2F6", "#FFFFFF"),
                     pants=ramp("#1E2E48", "#30486E", "#46628E"), shoes=ramp("#1A1A1E", "#3A3A44", "#E4E4E8"),
                     accent=ramp("#7E170F", "#AF2318"), paper=ramp("#AF2318", "#F2F4F6", "#3A4250"),
                     gold=ramp("#8A8A90", "#C8C8D0"), glass=ramp("#0C0C10", "#C4DCEE"))),
    "roberto": dict(
        out="assets/sprites/bosses/roberto.png", hair=hair_roberto, beard=beard_roberto,
        features=FEATURES_ROBERTO, torso=ROBERTO_TORSO,
        torso_rows=32, glasses="hooked",
        palette=dict(skin=ramp("#B4785C", "#E2AC8C", "#F2C8AC", "#FCDECA"), feature=["#241410"],
                     eye=["#F4F4F0"], lips=["#8A4034"], hair=ramp("#2C2A2A", "#4C4A4A", "#727070", "#9C9A98"),
                     beard=ramp("#2A2622", "#46403A", "#6E6C6A", "#9A9896"),
                     coat=ramp("#121A2E", "#1E2C4C", "#30446E", "#4A6090"), shirt=ramp("#7E9CC0", "#BCD2EC", "#E6F0FA"),
                     pants=ramp("#5A5246", "#847A68", "#A89E8A"), shoes=ramp("#24160C", "#4A3020", "#7A5A40"),
                     accent=ramp("#7E170F", "#AF2318"),
                     glass=ramp("#000000", "#C4DCEE"))),
}


def render(spec):
    frames = []
    for name in BOSS_POSES:
        cv, tint = compose(spec, name)
        cv.outline()
        frames.append(cv.to_rgba(spec["palette"], tint))
    return frames
