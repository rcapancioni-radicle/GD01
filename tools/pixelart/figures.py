#!/usr/bin/env python3
"""Composes the hand-drawn parts (parts.py) into the character sprite sheets.

Heads, torsos, shoes and props are drawn by hand; arms and legs are shaded
segments between the joints of each pose, so walk cycles and attacks are real
animation. Output keeps the layout declared in assets/sprites/sprites.json.

Usage: tools/pixelart/figures.py [id ...] [--preview DIR]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from canvas import Canvas, grid, hex_rgba, write_png  # noqa: E402
import parts  # noqa: E402
import bosses  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DANGER = "#FF9A3C"

# --- Palettes ------------------------------------------------------------------
BASE = {
    "feature": ["#2A1410"], "eye": ["#F4F4F0"], "lips": ["#A8584A"],
    "shoes": ["#0C0C10", "#2E2E36", "#6A6A76"],
    "accent": ["#7E170F", "#AF2318"],
    "gold": ["#A07818", "#E8C040"],
    "glass": ["#0C0C10", "#C4DCEE"],
    "prop": ["#2A160A", "#4E2E14", "#6E4420", "#8A5A2E"],
    "paper": ["#1E6A3A", "#E8F2EA", "#7CC090"],
    "ink": ["#0A0C12"],
}
SKIN = ["#C28474", "#EEC0AC", "#F9D6C8", "#FFECE4"]
SKIN_ROBERTO = ["#8A5036", "#BE7A56", "#E2A47C", "#F2C8A0"]
SKIN_ANGELO = ["#84492E", "#BA7450", "#DE9E76", "#F0C29A"]
WHITE_SHIRT = ["#A8B4C4", "#E6ECF2", "#FFFFFF"]


def ramp(*colors):
    return list(colors)


def palette(**families):
    p = dict(BASE)
    p.update(families)
    return p


# --- Poses ---------------------------------------------------------------------
# Joints in canvas coordinates. dy moves the upper body and the hips (the feet stay
# planted). Arms: shoulder -> elbow -> hand; legs: hip -> knee -> ankle.
SHOULDER_B, SHOULDER_F = (11.0, 18.5), (20.5, 18.5)
HIP_B, HIP_F = (13.5, 31.0), (18.5, 31.0)


def pose(dy=0, head_dx=0, back_arm=((10.5, 24.5), (10.5, 29.5)), front_arm=((21.5, 24.5), (22.0, 29.5)),
         back_leg=((14.0, 38.0), (14.0, 44.0), "flat"), front_leg=((19.0, 38.0), (19.0, 44.0), "flat"),
         prop="down", tint=None):
    return dict(dy=dy, head_dx=head_dx, back_arm=back_arm, front_arm=front_arm,
                back_leg=back_leg, front_leg=front_leg, prop=prop, tint=tint)


POSES = {
    "idle0": pose(),
    "idle1": pose(dy=1, back_arm=((10.5, 25.0), (10.5, 30.0)), front_arm=((21.5, 25.0), (22.0, 30.0))),
    # Contact: front leg forward, arms opposite.
    "walk0": pose(dy=1, back_arm=((12.5, 25.0), (15.0, 29.0)), front_arm=((19.5, 25.0), (17.5, 30.0)),
                  back_leg=((12.0, 38.0), (9.0, 43.0), "toe"), front_leg=((21.0, 37.5), (23.0, 44.0), "flat")),
    # Passing: front leg under the body, back leg lifted.
    "walk1": pose(back_arm=((11.0, 24.5), (12.0, 29.5)), front_arm=((21.0, 24.5), (21.5, 29.5)),
                  back_leg=((15.5, 37.0), (12.5, 41.5), "toe"), front_leg=((18.5, 38.0), (18.0, 44.0), "flat")),
    "walk2": pose(dy=1, back_arm=((9.5, 25.0), (8.0, 29.0)), front_arm=((22.5, 25.0), (25.0, 29.0)),
                  back_leg=((17.0, 37.5), (20.0, 44.0), "flat"), front_leg=((15.5, 38.0), (12.0, 43.0), "toe")),
    "walk3": pose(back_arm=((10.5, 24.5), (11.0, 29.5)), front_arm=((21.5, 24.5), (22.0, 29.5)),
                  back_leg=((14.0, 38.0), (14.0, 44.0), "flat"), front_leg=((20.0, 37.0), (16.5, 41.5), "toe")),
    # Wind-up: the prop raised behind the head.
    "windup": pose(head_dx=-1, back_arm=((12.5, 24.0), (15.0, 27.5)), front_arm=((15.5, 24.0), (10.0, 26.0)),
                   back_leg=((13.0, 38.0), (11.0, 44.0), "flat"), front_leg=((20.0, 38.0), (21.0, 44.0), "flat"),
                   prop="down"),
    # Swing: arm straight out, the prop hits in front.
    "swing": pose(dy=1, head_dx=1, back_arm=((9.0, 23.5), (7.0, 27.0)), front_arm=((24.5, 19.5), (27.5, 19.5)),
                  back_leg=((12.0, 38.0), (9.5, 44.0), "flat"), front_leg=((21.5, 37.5), (23.5, 44.0), "flat"),
                  prop="forward"),
    "jump": pose(back_arm=((8.5, 21.5), (6.5, 17.0)), front_arm=((23.5, 14.0), (24.5, 9.0)),
                 back_leg=((16.5, 35.5), (12.5, 40.0), "toe"), front_leg=((22.5, 35.0), (19.5, 41.0), "toe"),
                 prop="up_front"),
    "hurt": pose(dy=1, head_dx=-1, back_arm=((8.5, 23.0), (8.0, 18.5)), front_arm=((23.0, 24.0), (21.5, 19.5)),
                 back_leg=((13.0, 38.0), (11.0, 44.0), "flat"), front_leg=((20.5, 38.0), (22.0, 44.0), "flat"),
                 prop="none", tint=DANGER),
    "crouch": pose(dy=9, back_arm=((10.5, 33.0), (11.5, 38.0)), front_arm=((22.5, 33.0), (24.0, 37.5)),
                   back_leg=((18.0, 41.5), (13.0, 44.0), "toe"), front_leg=((24.0, 40.0), (23.5, 44.0), "flat")),
    "crouch_swing": pose(dy=9, head_dx=1, back_arm=((9.0, 32.0), (7.0, 36.0)), front_arm=((24.5, 28.5), (27.5, 28.5)),
                         back_leg=((18.0, 41.5), (13.0, 44.0), "toe"), front_leg=((24.0, 40.0), (23.5, 44.0), "flat"),
                         prop="forward"),
    # The boss "tell": pointing at the player, glasses on.
    "tell": pose(front_arm=((24.0, 15.5), (27.5, 12.0)), prop="none"),
}

PLAYER_POSES = ["idle0", "idle1", "walk0", "walk1", "walk2", "walk3", "windup", "swing", "jump", "hurt",
                "crouch", "crouch_swing", "climb0", "climb1"]
ENEMY_POSES = ["walk0", "walk1", "walk2", "walk3", "windup", "swing", "hurt"]

# --- Heroic body plan: ~4.5 heads, broad shoulders, longer legs, a guard stance --------
HERO_SHOULDER_B, HERO_SHOULDER_F = (12.5, 17.0), (22.0, 16.5)
HERO_HIP_B, HERO_HIP_F = (12.5, 27.5), (18.5, 27.5)
# Smear of a swing: (center, radius, from_deg, to_deg), angles clockwise from +x (down
# is +90), drawn as a pale crescent behind the arm.
HERO_POSES = {
    # Guard: weight forward, feet apart, the case held low in front.
    "idle0": pose(head_dx=0, back_arm=((10.5, 23.0), (11.5, 27.5)), front_arm=((23.5, 22.0), (25.0, 27.0)),
                  back_leg=((11.5, 36.0), (10.0, 44.0), "flat"), front_leg=((21.0, 35.5), (22.5, 44.0), "flat")),
    "idle1": pose(dy=1, head_dx=0, back_arm=((10.5, 23.0), (11.5, 28.0)), front_arm=((23.5, 22.5), (25.0, 27.5)),
                  back_leg=((11.5, 36.5), (10.0, 44.0), "flat"), front_leg=((21.0, 36.0), (22.5, 44.0), "flat")),
    # Long stride, arms opposite to the legs.
    "walk0": pose(dy=1, head_dx=0, back_arm=((12.5, 23.0), (16.0, 26.5)), front_arm=((20.5, 22.5), (18.0, 27.5)),
                  back_leg=((10.5, 36.0), (7.0, 43.0), "toe"), front_leg=((21.5, 35.0), (24.5, 44.0), "flat")),
    "walk1": pose(head_dx=0, back_arm=((10.5, 23.0), (12.0, 27.5)), front_arm=((22.0, 22.5), (22.5, 27.5)),
                  back_leg=((16.5, 34.5), (12.5, 40.0), "toe"), front_leg=((18.5, 36.0), (18.0, 44.0), "flat")),
    "walk2": pose(dy=1, head_dx=0, back_arm=((10.5, 23.0), (9.0, 27.0)), front_arm=((24.0, 22.0), (27.0, 26.0)),
                  back_leg=((18.0, 35.5), (22.0, 44.0), "flat"), front_leg=((13.5, 36.0), (9.5, 43.0), "toe")),
    "walk3": pose(head_dx=0, back_arm=((10.5, 23.0), (11.0, 27.5)), front_arm=((22.5, 22.5), (23.0, 27.5)),
                  back_leg=((13.5, 36.0), (13.5, 44.0), "flat"), front_leg=((20.5, 34.5), (17.0, 40.0), "toe")),
    # Swing in four beats: coil (case raised behind the shoulder), hit (arm straight,
    # crescent smear), follow-through (arm down, smear tail), recover.
    "windup": pose(dy=1, head_dx=0, back_arm=((12.5, 23.0), (16.5, 24.0)), front_arm=((16.0, 18.5), (11.5, 13.5)),
                   back_leg=((10.0, 36.5), (7.5, 44.0), "flat"), front_leg=((21.5, 35.5), (23.5, 44.0), "flat"),
                   prop="up"),
    "swing": dict(pose(dy=1, head_dx=2, back_arm=((10.5, 23.0), (9.0, 25.0)), front_arm=((26.0, 17.5), (29.5, 17.5)),
                       back_leg=((9.0, 36.5), (5.5, 44.0), "flat"), front_leg=((23.0, 35.0), (25.5, 44.0), "flat"),
                       prop="forward"), smear=((19.0, 22.0), 12.5, -72, 38)),
    "follow": dict(pose(dy=2, head_dx=2, back_arm=((10.5, 23.0), (9.0, 26.5)), front_arm=((25.0, 22.0), (27.0, 27.5)),
                        back_leg=((9.0, 36.5), (5.5, 44.0), "flat"), front_leg=((23.0, 35.5), (25.5, 44.0), "flat"),
                        prop="down"), smear=((19.0, 22.0), 12.5, 30, 80)),
    "recover": pose(dy=1, head_dx=0, back_arm=((10.5, 23.0), (11.0, 28.0)), front_arm=((24.0, 22.5), (25.5, 27.5)),
                    back_leg=((10.5, 36.5), (8.5, 44.0), "flat"), front_leg=((22.0, 35.5), (23.5, 44.0), "flat")),
    # Tucked jump, the case up in front.
    "jump": pose(head_dx=1, back_arm=((10.5, 23.0), (9.0, 15.5)), front_arm=((24.0, 13.5), (25.0, 8.5)),
                 back_leg=((15.5, 32.5), (11.0, 37.5), "toe"), front_leg=((23.0, 32.0), (21.0, 38.5), "toe"),
                 prop="up_front"),
    # Hit: thrown back, arms flung, the case lost for a moment.
    "hurt": pose(dy=1, head_dx=-2, back_arm=((10.5, 23.0), (9.0, 16.0)), front_arm=((23.5, 19.5), (26.0, 15.0)),
                 back_leg=((11.0, 36.5), (8.0, 44.0), "flat"), front_leg=((19.5, 36.0), (21.0, 43.0), "toe"),
                 prop="none", tint=DANGER),
    "crouch": dict(pose(dy=8, head_dx=0, back_arm=((10.5, 30.5), (12.0, 35.5)), front_arm=((24.0, 30.0), (25.5, 35.0)),
                        back_leg=((16.5, 39.5), (11.5, 44.0), "toe"), front_leg=((24.5, 38.0), (24.0, 44.0), "flat")),
                   arms_absolute=True),
    "crouch_swing": dict(pose(dy=8, head_dx=2, back_arm=((10.5, 29.5), (9.0, 33.5)), front_arm=((26.0, 25.5), (29.5, 25.5)),
                              back_leg=((16.5, 39.5), (11.5, 44.0), "toe"), front_leg=((24.5, 38.0), (24.0, 44.0), "flat"),
                              prop="forward"), arms_absolute=True, smear=((19.5, 30.0), 11.5, -62, 32)),
}

# Managers on the heroic body, each with its own silhouette.
_HURT = dict(dy=1, head_dx=-2, back_arm=((7.5, 20.5), (5.0, 16.0)), front_arm=((23.5, 19.5), (26.0, 15.0)),
             back_leg=((11.0, 36.5), (8.0, 44.0), "flat"), front_leg=((19.5, 36.0), (21.0, 43.0), "toe"),
             prop="none", tint=DANGER)
_MM_BACK = ((10.5, 23.0), (9.0, 27.5))           # clipboard held low behind
_XK_SHIELD = dict(back_arm=((19.5, 23.0), (22.5, 23.5)), front_arm=((22.5, 22.5), (24.5, 22.0)), prop="front")
HERO_POSES.update({
    # Micromanager: leaning in, finger pointed, clipboard in the other hand.
    "mm_walk0": dict(pose(dy=1, head_dx=0, back_arm=_MM_BACK, front_arm=((24.5, 20.5), (28.0, 20.0)),
                          back_leg=((12.0, 36.0), (9.5, 43.5), "toe"), front_leg=((20.5, 35.5), (22.5, 44.0), "flat")),
                     point=True, prop_hand="back"),
    "mm_walk1": dict(pose(head_dx=0, back_arm=_MM_BACK, front_arm=((24.5, 20.0), (28.0, 19.0)),
                          back_leg=((16.0, 35.0), (13.5, 40.5), "toe"), front_leg=((18.5, 36.0), (18.0, 44.0), "flat")),
                     point=True, prop_hand="back"),
    "mm_walk2": dict(pose(dy=1, head_dx=0, back_arm=_MM_BACK, front_arm=((24.5, 20.5), (28.0, 20.0)),
                          back_leg=((17.5, 35.5), (20.5, 44.0), "flat"), front_leg=((14.0, 36.0), (11.0, 43.5), "toe")),
                     point=True, prop_hand="back"),
    "mm_walk3": dict(pose(head_dx=0, back_arm=_MM_BACK, front_arm=((24.5, 20.0), (28.0, 19.0)),
                          back_leg=((14.0, 36.0), (14.0, 44.0), "flat"), front_leg=((20.0, 35.0), (17.5, 40.5), "toe")),
                     point=True, prop_hand="back"),
    # "Hai un minuto?": the finger goes up.
    "mm_windup": dict(pose(head_dx=1, back_arm=_MM_BACK, front_arm=((24.5, 18.0), (25.5, 11.5)),
                           back_leg=((12.0, 36.0), (10.5, 44.0), "flat"), front_leg=((20.5, 36.0), (22.0, 44.0), "flat")),
                      point=True, prop_hand="back"),
    # The grab: a lunge with the hand open, at shoulder height.
    "mm_swing": dict(pose(dy=1, head_dx=2, back_arm=_MM_BACK, front_arm=((26.5, 18.5), (30.0, 19.0)),
                          back_leg=((9.5, 36.5), (6.5, 44.0), "flat"), front_leg=((23.0, 35.0), (25.5, 44.0), "flat")),
                     prop_hand="back"),
    "mm_hurt": dict(pose(**_HURT)),
    # Excel keeper: hides behind a giant spreadsheet, raises it, hurls the sheets.
    "xk_walk0": dict(pose(dy=1, back_leg=((12.5, 36.0), (10.5, 44.0), "flat"), front_leg=((19.5, 35.5), (21.0, 43.5), "toe"),
                          **_XK_SHIELD)),
    "xk_walk1": dict(pose(back_leg=((14.5, 35.5), (13.0, 41.0), "toe"), front_leg=((18.0, 36.0), (18.0, 44.0), "flat"),
                          **_XK_SHIELD)),
    "xk_walk2": dict(pose(dy=1, back_leg=((16.5, 35.5), (18.5, 44.0), "flat"), front_leg=((14.5, 36.0), (12.5, 43.5), "toe"),
                          **_XK_SHIELD)),
    "xk_walk3": dict(pose(back_leg=((14.0, 36.0), (14.0, 44.0), "flat"), front_leg=((19.0, 35.5), (17.0, 41.0), "toe"),
                          **_XK_SHIELD)),
    "xk_windup": dict(pose(head_dx=-1, back_arm=((14.0, 23.0), (17.0, 6.0)), front_arm=((22.0, 12.5), (20.5, 5.0)),
                           back_leg=((11.5, 36.0), (9.5, 44.0), "flat"), front_leg=((20.0, 36.0), (21.5, 44.0), "flat"),
                           prop="front")),
    "xk_swing": dict(pose(dy=1, head_dx=2, back_arm=((10.5, 23.0), (9.0, 25.0)), front_arm=((25.5, 20.5), (29.0, 23.0)),
                          back_leg=((9.5, 36.5), (6.5, 44.0), "flat"), front_leg=((23.0, 35.0), (25.5, 44.0), "flat"),
                          prop="none")),
    "xk_hurt": dict(pose(**_HURT)),
})
MICRO_POSES = ["mm_walk0", "mm_walk1", "mm_walk2", "mm_walk3", "mm_windup", "mm_swing", "mm_hurt"]
KEEPER_POSES = ["xk_walk0", "xk_walk1", "xk_walk2", "xk_walk3", "xk_windup", "xk_swing", "xk_hurt"]

HERO_PLAYER_POSES = ["idle0", "idle1", "walk0", "walk1", "walk2", "walk3", "windup", "swing", "follow", "recover",
                     "jump", "hurt", "crouch", "crouch_swing", "climb0", "climb1"]

SMEAR = ["#FFFFFF", "#C8DCF0"]

BODIES = {
    "classic": dict(poses=POSES, shoulders=(SHOULDER_B, SHOULDER_F), hips=(HIP_B, HIP_F),
                    face=parts.FACE, face_xy=(parts.FACE_X, parts.FACE_Y), hair=parts.HAIR,
                    torso=parts.TORSO, torso_xy=(parts.TORSO_X, parts.TORSO_Y),
                    torso_back=parts.TORSO_BACK, head_back=parts.HEAD_BACK,
                    arm_r=(2.1, 1.9), leg_r=(2.7, 2.3), hand_r=1.6, back_shoulder_y=18.0, back_hip_y=31.0, back_shoulders_x=(10.5, 21.0),
                    skirt=parts.SKIRT, skirt_xy=(parts.TORSO_X - 1, 29), hair_extra=parts.HAIR_EXTRA,
                    glasses=parts.GLASSES, beard=parts.BEARD, skirt_long=parts.SKIRT_LONG),
    "heroic": dict(poses=HERO_POSES, shoulders=(HERO_SHOULDER_B, HERO_SHOULDER_F), hips=(HERO_HIP_B, HERO_HIP_F),
                   face=parts.HERO_FACE, face_xy=(parts.HERO_FACE_X, parts.HERO_FACE_Y), hair=parts.HERO_HAIR,
                   torso=parts.HERO_TORSO, torso_xy=(parts.HERO_TORSO_X, parts.HERO_TORSO_Y),
                   torso_back=parts.HERO_TORSO_BACK, head_back=parts.HERO_HEAD_BACK,
                   arm_r=(2.4, 2.1), leg_r=(3.0, 2.5), hand_r=1.9, back_shoulder_y=16.5, back_hip_y=27.5, back_shoulders_x=(9.5, 22.0),
                   skirt=parts.HERO_SKIRT, skirt_xy=(parts.HERO_TORSO_X, 26), hair_extra=parts.HERO_HAIR_EXTRA,
                   glasses=parts.HERO_GLASSES, beard=parts.HERO_BEARD, skirt_long=parts.HERO_SKIRT_LONG),
}


def body_of(spec):
    return BODIES[spec.get("body", "classic")]


# --- Composition ---------------------------------------------------------------
def add(p, dy):
    return (p[0], p[1] + dy)


def draw_arm(cv, spec, shoulder, elbow, hand, shift):
    sleeve, forearm = spec.get("sleeve", "coat"), spec.get("forearm", spec.get("sleeve", "coat"))
    top = 3 if sleeve == "coat" else 2
    body = body_of(spec)
    upper_r, fore_r = body["arm_r"]
    cv.limb(shoulder, elbow, upper_r, sleeve, shift=shift, top=top)
    hx, hy = hand
    ex, ey = elbow
    # Wrist a little before the hand center.
    d = max(((hx - ex) ** 2 + (hy - ey) ** 2) ** 0.5, 1e-6)
    wrist = (hx - (hx - ex) / d * 1.6, hy - (hy - ey) / d * 1.6)
    cv.limb(elbow, wrist, fore_r, forearm, shift=shift, top=top if forearm == sleeve else 2)
    if forearm == sleeve and spec.get("cuff"):
        cv.limb(wrist, wrist, 1.4, "shirt", shift=shift)
    cv.limb(hand, hand, body["hand_r"], "skin", shift=shift)


def draw_leg(cv, spec, hip, knee, ankle, shoe, shift):
    fam = spec.get("leg", "pants")
    thigh_r, shin_r = body_of(spec)["leg_r"]
    cv.limb(hip, knee, thigh_r, fam, shift=shift)
    cv.limb(knee, ankle, shin_r, fam, shift=shift)
    ax, ay = int(round(ankle[0])), int(round(ankle[1]))
    if shoe == "flat":
        cv.stamp(parts.SHOE["flat"], ax - 2, 45, shift=shift)
    else:
        cv.stamp(parts.SHOE["toe"], ax - 2, ay, shift=shift)


def draw_finger(cv, elbow, hand):
    """Index finger pointing on from the hand, along the forearm (2 px)."""
    dx, dy = hand[0] - elbow[0], hand[1] - elbow[1]
    d = max((dx * dx + dy * dy) ** 0.5, 1e-6)
    for k in (2.0, 3.0):
        cv.put(int(round(hand[0] + dx / d * k)), int(round(hand[1] + dy / d * k)), ("skin", 2))


def draw_prop(cv, spec, fr, hand):
    name = spec.get("prop")
    if not name or fr["prop"] == "none":
        return
    art, ax, ay = parts.PROPS[name]
    rows = grid(art)
    hx, hy = int(round(hand[0])), int(round(hand[1]))
    where = fr["prop"]
    if where == "down":
        cv.stamp(rows, hx - ax, hy + 1 - ay)
    elif where in ("up", "up_front"):
        cv.stamp(rows[::-1], hx - ax, hy - len(rows))
    elif where == "front":
        cv.stamp(rows, hx - ax, hy - ay)
    elif where == "forward":
        # Rotated a quarter turn: the case swings flat in front of the hand.
        rot = ["".join(r[i] if i < len(r) else "." for r in reversed(rows)) for i in range(len(rows[0]))]
        cv.stamp(rot, hx, hy - len(rot) // 2)


def skirt_remap(spec):
    fam = spec.get("skirt_family", "skirt")
    return {"coat": fam, "pants": fam}


def draw_head(cv, spec, x, y, wear_glasses):
    body = body_of(spec)
    face = body["face"]
    if spec.get("body") == "heroic":
        face = parts.HERO_FACES.get(spec.get("face", "square"), face)
    cv.stamp(face, x, y)
    hair, hdx, hdy = body["hair"][spec["hair"]]
    extra = body["hair_extra"].get(spec.get("hair_extra"))
    if extra:
        cv.stamp(extra[0], x + extra[1], y + extra[2])
    cv.stamp(hair, x + hdx, y + hdy)
    if spec.get("beard"):
        art, bdx, bdy = body["beard"][spec["beard"]]
        cv.stamp(art, x + bdx, y + bdy)
    if wear_glasses:
        art, gdx, gdy = body["glasses"][spec["glasses"]]
        cv.stamp(art, x + gdx, y + gdy)
    if spec.get("hat"):
        art, tdx, tdy = parts.HERO_HATS[spec["hat"]]
        cv.stamp(art, x + tdx, y + tdy)


def draw_smear(cv, smear):
    """Pale crescent of a swing (2 px thick), under the arm and the prop."""
    import math
    (cx, cy), r, a0, a1 = smear
    steps = int(abs(a1 - a0) * r / 25) + 8
    for i in range(steps + 1):
        a = math.radians(a0 + (a1 - a0) * i / steps)
        for k, color in enumerate(SMEAR):
            x, y = int(round(cx + (r - k) * math.cos(a))), int(round(cy + (r - k) * math.sin(a)))
            if cv.get(x, y) is None:
                cv.put(x, y, color)


def compose(spec, pose_name):
    cv = Canvas(32, 48)
    if pose_name.startswith("climb"):
        compose_back(cv, spec, pose_name == "climb1")
        return cv, None
    body = body_of(spec)
    fr = body["poses"][pose_name]
    dy = fr["dy"]
    (shb, shf), (hpb, hpf) = body["shoulders"], body["hips"]
    sb, sf = add(shb, dy), add(shf, dy)
    hb, hf = add(hpb, dy), add(hpf, dy)
    absolute = fr.get("arms_absolute", pose_name in ("crouch", "crouch_swing") and body is BODIES["classic"])
    arm_dy = 0 if absolute else dy
    be, bh = (add(p, arm_dy) for p in fr["back_arm"])
    fe, fh = (add(p, arm_dy) for p in fr["front_arm"])
    if fr.get("smear"):
        draw_smear(cv, fr["smear"])
    # Back arm and back leg are one shade darker.
    draw_arm(cv, spec, sb, be, bh, 1)
    if fr.get("prop_hand") == "back":
        draw_prop(cv, spec, fr, bh)
    bk, ba, bs = fr["back_leg"]
    fk, fa, fs = fr["front_leg"]
    draw_leg(cv, spec, hb, bk, ba, bs, 1)
    draw_leg(cv, spec, hf, fk, fa, fs, 0)
    if spec.get("skirt"):
        skx, sky = body["skirt_xy"]
        cv.stamp(body["skirt_long"] if spec["skirt"] == "long" else body["skirt"], skx, sky + dy,
                 remap=skirt_remap(spec))
    tx, ty = body["torso_xy"]
    cv.stamp(body["torso"][spec["torso"]], tx, ty + dy,
             remap={"pants": skirt_remap(spec)["pants"]} if spec.get("skirt") else None)
    glasses = spec.get("glasses") and (not spec.get("glasses_hooked") or pose_name in ("tell", "swing"))
    if spec.get("glasses_hooked") and not glasses:
        cv.stamp("gggg", tx + 6, ty + dy + 4)
    fx, fy = body["face_xy"]
    draw_head(cv, spec, fx + fr["head_dx"], fy + dy, glasses)
    draw_arm(cv, spec, sf, fe, fh, 0)
    if fr.get("point"):
        draw_finger(cv, fe, fh)
    if fr.get("prop_hand") != "back":
        draw_prop(cv, spec, fr, fh)
    return cv, fr["tint"]


def compose_back(cv, spec, alt):
    """Seen from behind on a ladder: arms up on the rungs, legs alternating."""
    body = body_of(spec)
    sy, hy = body["back_shoulder_y"], body["back_hip_y"]
    left_hand, right_hand = ((9.0, 4.5), (22.5, 8.5)) if not alt else ((9.0, 8.5), (22.5, 4.5))
    left_foot, right_foot = ((13.5, 44.0), (18.5, 40.0)) if not alt else ((13.5, 40.0), (18.5, 44.0))
    dy = 1 if alt else 0
    bx, fx_ = body["back_shoulders_x"]
    for hand, shoulder in ((left_hand, (bx, sy + dy)), (right_hand, (fx_, sy + dy))):
        elbow = ((hand[0] + shoulder[0]) / 2 + (-1.5 if hand[0] < 16 else 1.5), (hand[1] + shoulder[1]) / 2)
        draw_arm(cv, spec, shoulder, elbow, hand, 0)
    fam = spec.get("leg", "pants")
    thigh_r, shin_r = body["leg_r"]
    for hip, foot in (((13.5, hy + dy), left_foot), ((18.5, hy + dy), right_foot)):
        knee = (hip[0], (hip[1] + foot[1]) / 2)
        cv.limb(hip, knee, thigh_r, fam)
        cv.limb(knee, foot, shin_r, fam)
        fx, fy = int(round(foot[0])), int(round(foot[1]))
        cv.stamp("bbbbb\nbBBbb\nbbbbb", fx - 2, fy + 1)
    if spec.get("skirt"):
        skx, sky = body["skirt_xy"]
        cv.stamp(body["skirt_long"] if spec["skirt"] == "long" else body["skirt"], skx, sky + dy,
                 remap=skirt_remap(spec))
    tx, ty = body["torso_xy"]
    fx, fy = body["face_xy"]
    cv.stamp(body["torso_back"], tx, ty + dy)
    cv.stamp(body["head_back"], fx, fy + dy)
    if spec.get("hair_extra") == "ponytail":
        cv.stamp(parts.PONYTAIL_BACK, fx + 4, fy + dy + 11)
    elif spec.get("hair_extra") == "bun":
        cv.stamp(parts.HAIR_EXTRA["bun"][0], fx + 3, fy + dy - 3)


def render_frames(spec, poses):
    frames = []
    for name in poses:
        cv, tint = compose(spec, name)
        cv.outline()
        frames.append(cv.to_rgba(spec["palette"], tint))
    return frames


def mix(frame, color, amount, keep_alpha=True):
    c = hex_rgba(color)
    out = bytearray(frame)
    for i in range(0, len(out), 4):
        if out[i + 3]:
            for k in range(3):
                out[i + k] = int(out[i + k] * (1 - amount) + c[k] * amount)
    return out


def desaturate(frame, amount):
    out = bytearray(frame)
    for i in range(0, len(out), 4):
        g = int(0.3 * out[i] + 0.59 * out[i + 1] + 0.11 * out[i + 2])
        for k in range(3):
            out[i + k] = int(out[i + k] * (1 - amount) + g * amount)
    return out


def frozen(frame, w, h):
    """Frozen "in a meeting": desaturated, cold blue, inside a glass box."""
    out = mix(desaturate(frame, 0.85), "#6A8AB8", 0.35)
    glass, edge = hex_rgba("#9FB4C8"), hex_rgba("#C8D8E8")
    for y in range(h):
        for x in range(4, 28):
            i = (y * w + x) * 4
            border = x in (4, 27) or y in (0, h - 1)
            shine = (x + y) % 11 == 0 and 6 < x < 14
            c = edge if border or shine else glass
            a = 255 if border else (150 if shine else 77)
            src = out[i:i + 4]
            sa = src[3] / 255.0
            fa = a / 255.0
            oa = fa + sa * (1 - fa)
            for k in range(3):
                out[i + k] = int((c[k] * fa + src[k] * sa * (1 - fa)) / oa) if oa else 0
            out[i + 3] = int(oa * 255)
    return out


def sheet(spec):
    kind = spec.get("kind", "frames")
    if kind == "npc":
        idle = render_frames(spec, ["idle0", "idle1"])
        return [frozen(idle[0], 32, 48)] + idle
    if kind == "dummy":
        base = render_frames(spec, ["idle0"])[0]
        base = mix(base, "#B08850", 0.55)
        wood = hex_rgba("#6B4A2A")
        for y in range(45, 48):
            for x in range(8, 24):
                i = (y * 32 + x) * 4
                base[i:i + 4] = bytes(wood)
        return [base, mix(base, "#FFFFFF", 0.7)]
    return render_frames(spec, spec["poses"])


# --- Cast ----------------------------------------------------------------------
SUIT_GREY = ramp("#2A2D33", "#44484F", "#5E636C", "#7C828C")
SUIT_GREEN = ramp("#232B22", "#38453A", "#4E5E4E", "#6A7C68")
DARK_PANTS = ramp("#1A1C20", "#2A2D33", "#3E424A")
TIGHTS = ramp("#16161C", "#24242C", "#34343E")
# Sheer tights: the legs read as legs under a skirt (at 32x48 dark tights made the
# women look like their colleagues in trousers; play-tested: "I see no women").
SHEER = ramp("#80564A", "#B0806E", "#D4A490")
JEANS = ramp("#1E2E48", "#30486E", "#46628E")


def person(out, poses, **kw):
    return dict(out=out, poses=poses, **kw)


CAST = {
    # The player: navy suit and tie, briefcase with the Radicle band.
    # Heroic body plan (pilot): Radicle-red tie, wider navy ramp for crisper shading.
    "client": person(
        "assets/sprites/player/client.png", HERO_PLAYER_POSES, body="heroic", torso="suit", hair="short",
        prop="briefcase",
        palette=palette(skin=SKIN, hair=ramp("#20140C", "#3E2616", "#5E3C22", "#7A5030"),
                        coat=ramp("#0C1222", "#1C2A4C", "#344E88", "#6A8CD0"), shirt=WHITE_SHIRT,
                        tie=ramp("#7E170F", "#C8301E"), pants=ramp("#0C1222", "#1C2A4C", "#3A5490"))),
    # The client (woman): teal suit with a skirt, ponytail.
    # Heroic body plan, like the client: Radicle-red lapel pin, wider teal ramp.
    "client_f": person(
        "assets/sprites/player/client_f.png", HERO_PLAYER_POSES, body="heroic", face="soft", torso="blazer_f", hair="tied",
        hair_extra="ponytail", skirt="short", prop="briefcase",
        palette=palette(skin=SKIN, hair=ramp("#2E160C", "#5A3018", "#7E4826", "#A06638"), lips=["#B8404A"],
                        coat=ramp("#0E2026", "#1E4450", "#326E80", "#5AA4B8"), shirt=WHITE_SHIRT,
                        skirt=ramp("#0E2026", "#1C3A46", "#2E5A6C"), pants=TIGHTS,
                        accent=["#7E170F", "#C8301E"])),
    # Managers.
    "micromanager": person(
        "assets/sprites/enemies/micromanager.png", MICRO_POSES, body="heroic", torso="suit", hair="short",
        prop="clipboard",
        palette=palette(skin=SKIN, hair=ramp("#1C1410", "#3B2F2A", "#56463E", "#6E5A50"), coat=SUIT_GREY,
                        shirt=WHITE_SHIRT, tie=ramp("#8A6A1E", "#D2A840"), pants=DARK_PANTS)),
    "excel_keeper": person(
        "assets/sprites/enemies/excel_keeper.png", KEEPER_POSES, body="heroic", torso="suit", hair="short",
        glasses="square", prop="sheet_big",
        palette=palette(skin=SKIN, hair=ramp("#3A2E24", "#6B5A4A", "#8A7862", "#A8967E"), coat=SUIT_GREEN,
                        shirt=WHITE_SHIRT, tie=ramp("#12502C", "#1E7A45"), pants=DARK_PANTS)),
    # The Legacy keeper (steampunk machine hall): frock coat, top hat, monocle, a
    # stack of punch cards for shield and ammunition.
    "legacy_keeper": person(
        "assets/sprites/enemies/legacy_keeper.png", KEEPER_POSES, body="heroic", torso="suit", hair="short",
        glasses="monocle", hat="top", prop="punch_cards",
        palette=palette(skin=SKIN, hair=ramp("#4A4A50", "#7A7A82", "#A2A2AA", "#C4C4CC"),
                        coat=ramp("#140E12", "#24181F", "#3A2832", "#563C4A"), shirt=WHITE_SHIRT,
                        tie=ramp("#6B5020", "#C69B3E"), pants=ramp("#140E12", "#24181F", "#3A2832"),
                        prop=["#0E0A0C", "#2A2026", "#3E3038", "#5A4652"], accent=["#7E170F", "#C8301E"],
                        paper=["#6E5A3A", "#E9DDBF", "#3A2C1E"])),
    "micromanager_f": person(
        "assets/sprites/enemies/micromanager_f.png", MICRO_POSES, body="heroic", face="soft", torso="blazer_f", hair="long",
        skirt="short", prop="clipboard",
        palette=palette(skin=SKIN, hair=ramp("#4A140C", "#7E2814", "#A8401E", "#CC6232"), lips=["#B8303A"],
                        coat=ramp("#24101E", "#3E1C34", "#5C2C4E", "#80446E"), shirt=WHITE_SHIRT,
                        skirt=ramp("#24101E", "#3E1C34", "#5C2C4E"), pants=SHEER)),
    "excel_keeper_f": person(
        "assets/sprites/enemies/excel_keeper_f.png", KEEPER_POSES, body="heroic", face="soft", torso="blazer_f", hair="long",
        skirt="short", prop="sheet_big",
        palette=palette(skin=SKIN, hair=ramp("#7A5A2A", "#B08A48", "#D2AE66", "#EED08A"), lips=["#B8404A"],
                        coat=SUIT_GREEN, shirt=WHITE_SHIRT, skirt=ramp("#232B22", "#38453A", "#4E5E4E"),
                        pants=SHEER)),
    "micromanager_senior": person(
        "assets/sprites/enemies/micromanager_senior.png", MICRO_POSES, body="heroic", face="old", torso="suit", hair="tied",
        prop="clipboard",
        hair_extra="bun", skirt="short", glasses="square",
        palette=palette(skin=SKIN, hair=ramp("#6E6E72", "#A2A2A8", "#C4C4CA", "#E2E2E6"), lips=["#A8384A"],
                        coat=ramp("#16171B", "#26282E", "#383B44", "#50545E"), shirt=WHITE_SHIRT,
                        tie=ramp("#4E2468", "#7A3FA0"), skirt=ramp("#121316", "#1E2024", "#2E3036"),
                        pants=SHEER)),
    # Training dummy: a cardboard cut-out of a manager.
    "training_dummy": person(
        "assets/sprites/props/training_dummy.png", ["idle0"], body="heroic", kind="dummy", torso="suit", hair="short",
        palette=palette(skin=SKIN, hair=ramp("#1C1410", "#3B2F2A", "#56463E", "#6E5A50"), coat=SUIT_GREY,
                        shirt=WHITE_SHIRT, tie=ramp("#8A6A1E", "#D2A840"), pants=DARK_PANTS)),
    # Silicon Valley icons (unnamed homages): frozen, idle0, idle1.
    "visionary": person(
        "assets/sprites/npc/visionary.png", None, body="heroic", kind="npc", torso="sweater", hair="short", beard="full",
        glasses="round",
        palette=palette(skin=SKIN, hair=ramp("#1A1A1A", "#303030", "#484848", "#5E5E5E"),
                        coat=ramp("#060606", "#141414", "#242424", "#343434"), pants=JEANS)),
    "hoodie_founder": person(
        "assets/sprites/npc/hoodie_founder.png", None, body="heroic", kind="npc", torso="hoodie", hair="short",
        palette=palette(skin=SKIN, hair=ramp("#2E1E10", "#6B4A2A", "#8A6440", "#A88058"),
                        coat=ramp("#4A4E54", "#6E737A", "#8A8F96", "#A6ABB2"),
                        shirt=ramp("#D8D8D8", "#EEEEEE"), pants=JEANS)),
    "pc_pioneer": person(
        "assets/sprites/npc/pc_pioneer.png", None, body="heroic", kind="npc", torso="sweater", hair="messy", glasses="big",
        palette=palette(skin=SKIN, hair=ramp("#6A5030", "#A08050", "#C0A070", "#DCC090"),
                        coat=ramp("#3E2A52", "#5E4478", "#7A5A9A", "#9678B8"),
                        pants=ramp("#3A3026", "#584A3C", "#6B5A4A"))),
    "garage_founder": person(
        "assets/sprites/npc/garage_founder.png", None, body="heroic", kind="npc", torso="work", hair="short", beard="long",
        palette=palette(skin=SKIN, hair=ramp("#2A1C12", "#5A4030", "#7A5A44", "#967258"),
                        coat=ramp("#8A7C5E", "#B0A27E", "#C8B890", "#DED0A8"),
                        shirt=ramp("#8A7C5E", "#9A8C6E"), pants=ramp("#2A3440", "#3E4C5A", "#4A5A6A"))),
    "rocket_founder": person(
        "assets/sprites/npc/rocket_founder.png", None, body="heroic", kind="npc", torso="leather", hair="short",
        palette=palette(skin=SKIN, hair=ramp("#101010", "#2A2A2A", "#3E3E3E", "#525252"),
                        coat=ramp("#1A1A1C", "#2E2E32", "#44444A", "#626268"),
                        shirt=ramp("#0E0E10", "#18181C"), pants=ramp("#0E0E10", "#1C1C20", "#2C2C32"))),
    "admiral_coder": person(
        "assets/sprites/npc/admiral_coder.png", None, body="heroic", kind="npc", torso="uniform", hair="bob", skirt="short",
        palette=palette(skin=SKIN, hair=ramp("#8A8A8E", "#B4B4B8", "#D0D0D4", "#E8E8EC"), lips=["#A8384A"],
                        coat=ramp("#0E1428", "#1E2A4A", "#2E3E68", "#465A8A"), shirt=WHITE_SHIRT,
                        skirt=ramp("#0E1428", "#1E2A4A", "#2E3E68"), pants=TIGHTS)),
    "first_programmer": person(
        "assets/sprites/npc/first_programmer.png", None, body="heroic", kind="npc", torso="dress", hair="tied",
        hair_extra="bun", skirt="long", skirt_family="coat",
        palette=palette(skin=SKIN, hair=ramp("#120C08", "#2A1E18", "#443228", "#5A4436"), lips=["#A8384A"],
                        coat=ramp("#2A1834", "#44284E", "#5A3A6A", "#76508A"), shirt=WHITE_SHIRT,
                        pants=TIGHTS)),
}


def main(argv):
    preview = None
    if "--preview" in argv:
        i = argv.index("--preview")
        preview = argv[i + 1]
        argv = argv[:i] + argv[i + 2:]
    ids = argv or list(CAST) + list(bosses.BOSSES)
    for cid in ids:
        if cid in bosses.BOSSES:
            spec = bosses.BOSSES[cid]
            out = os.path.join(preview, cid + ".png") if preview else os.path.join(ROOT, spec["out"])
            os.makedirs(os.path.dirname(out), exist_ok=True)
            write_png(bosses.render(spec), bosses.W, bosses.H, out, scale=4 if preview else 1)
            print(out)
            continue
        spec = CAST[cid]
        frames = sheet(spec)
        out = os.path.join(preview, cid + ".png") if preview else os.path.join(ROOT, spec["out"])
        os.makedirs(os.path.dirname(out), exist_ok=True)
        write_png(frames, 32, 48, out, scale=6 if preview else 1)
        print(out)


if __name__ == "__main__":
    main(sys.argv[1:])
