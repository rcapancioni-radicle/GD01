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
SKIN = ["#B87A66", "#ECBCA2", "#F8D6C2", "#FFEADE"]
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


# --- Composition ---------------------------------------------------------------
def add(p, dy):
    return (p[0], p[1] + dy)


def draw_arm(cv, spec, shoulder, elbow, hand, shift):
    sleeve, forearm = spec.get("sleeve", "coat"), spec.get("forearm", spec.get("sleeve", "coat"))
    top = 3 if sleeve == "coat" else 2
    cv.limb(shoulder, elbow, 2.1, sleeve, shift=shift, top=top)
    hx, hy = hand
    ex, ey = elbow
    # Wrist a little before the hand center.
    d = max(((hx - ex) ** 2 + (hy - ey) ** 2) ** 0.5, 1e-6)
    wrist = (hx - (hx - ex) / d * 1.6, hy - (hy - ey) / d * 1.6)
    cv.limb(elbow, wrist, 1.9, forearm, shift=shift, top=top if forearm == sleeve else 2)
    if forearm == sleeve and spec.get("cuff"):
        cv.limb(wrist, wrist, 1.4, "shirt", shift=shift)
    cv.limb(hand, hand, 1.6, "skin", shift=shift)


def draw_leg(cv, spec, hip, knee, ankle, shoe, shift):
    fam = spec.get("leg", "pants")
    cv.limb(hip, knee, 2.7, fam, shift=shift)
    cv.limb(knee, ankle, 2.3, fam, shift=shift)
    ax, ay = int(round(ankle[0])), int(round(ankle[1]))
    if shoe == "flat":
        cv.stamp(parts.SHOE["flat"], ax - 2, 45, shift=shift)
    else:
        cv.stamp(parts.SHOE["toe"], ax - 2, ay, shift=shift)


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
    elif where == "forward":
        # Rotated a quarter turn: the case swings flat in front of the hand.
        rot = ["".join(r[i] if i < len(r) else "." for r in reversed(rows)) for i in range(len(rows[0]))]
        cv.stamp(rot, hx, hy - len(rot) // 2)


def skirt_remap(spec):
    fam = spec.get("skirt_family", "skirt")
    return {"coat": fam, "pants": fam}


def draw_head(cv, spec, x, y, wear_glasses):
    cv.stamp(parts.FACE, x, y)
    hair, hdx, hdy = parts.HAIR[spec["hair"]]
    extra = parts.HAIR_EXTRA.get(spec.get("hair_extra"))
    if extra:
        cv.stamp(extra[0], x + extra[1], y + extra[2])
    cv.stamp(hair, x + hdx, y + hdy)
    if spec.get("beard"):
        art, bdx, bdy = parts.BEARD[spec["beard"]]
        cv.stamp(art, x + bdx, y + bdy)
    if wear_glasses:
        art, gdx, gdy = parts.GLASSES[spec["glasses"]]
        cv.stamp(art, x + gdx, y + gdy)


def compose(spec, pose_name):
    cv = Canvas(32, 48)
    if pose_name.startswith("climb"):
        compose_back(cv, spec, pose_name == "climb1")
        return cv, None
    fr = POSES[pose_name]
    dy = fr["dy"]
    sb, sf = add(SHOULDER_B, dy), add(SHOULDER_F, dy)
    hb, hf = add(HIP_B, dy), add(HIP_F, dy)
    arm_dy = dy if pose_name not in ("crouch", "crouch_swing") else 0
    be, bh = (add(p, arm_dy - (0 if arm_dy == dy else 0)) for p in fr["back_arm"])
    fe, fh = (add(p, arm_dy) for p in fr["front_arm"])
    if pose_name in ("crouch", "crouch_swing"):
        be, bh, fe, fh = fr["back_arm"][0], fr["back_arm"][1], fr["front_arm"][0], fr["front_arm"][1]
    # Back arm and back leg are one shade darker.
    draw_arm(cv, spec, sb, be, bh, 1)
    bk, ba, bs = fr["back_leg"]
    fk, fa, fs = fr["front_leg"]
    draw_leg(cv, spec, hb, bk, ba, bs, 1)
    draw_leg(cv, spec, hf, fk, fa, fs, 0)
    if spec.get("skirt"):
        cv.stamp(parts.SKIRT_LONG if spec["skirt"] == "long" else parts.SKIRT,
                 parts.TORSO_X - 1, 29 + dy, remap=skirt_remap(spec))
    cv.stamp(parts.TORSO[spec["torso"]], parts.TORSO_X, parts.TORSO_Y + dy,
             remap={"pants": skirt_remap(spec)["pants"]} if spec.get("skirt") else None)
    glasses = spec.get("glasses") and (not spec.get("glasses_hooked") or pose_name in ("tell", "swing"))
    if spec.get("glasses_hooked") and not glasses:
        cv.stamp("gggg", parts.TORSO_X + 6, parts.TORSO_Y + dy + 4)
    draw_head(cv, spec, parts.FACE_X + fr["head_dx"], parts.FACE_Y + dy, glasses)
    draw_arm(cv, spec, sf, fe, fh, 0)
    draw_prop(cv, spec, fr, fh)
    return cv, fr["tint"]


def compose_back(cv, spec, alt):
    """Seen from behind on a ladder: arms up on the rungs, legs alternating."""
    left_hand, right_hand = ((9.0, 4.5), (22.5, 8.5)) if not alt else ((9.0, 8.5), (22.5, 4.5))
    left_foot, right_foot = ((13.5, 44.0), (18.5, 40.0)) if not alt else ((13.5, 40.0), (18.5, 44.0))
    dy = 1 if alt else 0
    for hand, shoulder in ((left_hand, (10.5, 18.0 + dy)), (right_hand, (21.0, 18.0 + dy))):
        elbow = ((hand[0] + shoulder[0]) / 2 + (-1.5 if hand[0] < 16 else 1.5), (hand[1] + shoulder[1]) / 2)
        draw_arm(cv, spec, shoulder, elbow, hand, 0)
    fam = spec.get("leg", "pants")
    for hip, foot in (((13.5, 31.0 + dy), left_foot), ((18.5, 31.0 + dy), right_foot)):
        knee = (hip[0], (hip[1] + foot[1]) / 2)
        cv.limb(hip, knee, 2.7, fam)
        cv.limb(knee, foot, 2.3, fam)
        fx, fy = int(round(foot[0])), int(round(foot[1]))
        cv.stamp("bbbbb\nbBBbb\nbbbbb", fx - 2, fy + 1)
    if spec.get("skirt"):
        cv.stamp(parts.SKIRT_LONG if spec["skirt"] == "long" else parts.SKIRT,
                 parts.TORSO_X - 1, 29 + dy, remap=skirt_remap(spec))
    cv.stamp(parts.TORSO_BACK, parts.TORSO_X, parts.TORSO_Y + dy)
    cv.stamp(parts.HEAD_BACK, parts.FACE_X, parts.FACE_Y + dy)
    if spec.get("hair_extra") == "ponytail":
        cv.stamp(parts.PONYTAIL_BACK, parts.FACE_X + 4, parts.FACE_Y + dy + 11)
    elif spec.get("hair_extra") == "bun":
        cv.stamp(parts.HAIR_EXTRA["bun"][0], parts.FACE_X + 3, parts.FACE_Y + dy - 3)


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
JEANS = ramp("#1E2E48", "#30486E", "#46628E")


def person(out, poses, **kw):
    return dict(out=out, poses=poses, **kw)


CAST = {
    # The player: navy suit and tie, briefcase with the Radicle band.
    "client": person(
        "assets/sprites/player/client.png", PLAYER_POSES, torso="suit", hair="short", prop="briefcase",
        palette=palette(skin=SKIN, hair=ramp("#20140C", "#3E2616", "#5E3C22", "#7A5030"),
                        coat=ramp("#121A2C", "#1E2A48", "#2E4270", "#4A64A0"), shirt=WHITE_SHIRT,
                        tie=ramp("#1E3E78", "#3E72B8"), pants=ramp("#141C30", "#222E4C", "#34466E"))),
    # The client (woman): teal suit with a skirt, ponytail.
    "client_f": person(
        "assets/sprites/player/client_f.png", PLAYER_POSES, torso="blazer_f", hair="tied", hair_extra="ponytail",
        skirt="short", prop="briefcase",
        palette=palette(skin=SKIN, hair=ramp("#2E160C", "#5A3018", "#7E4826", "#A06638"), lips=["#B8404A"],
                        coat=ramp("#142830", "#224650", "#306270", "#4A8494"), shirt=WHITE_SHIRT,
                        skirt=ramp("#10222A", "#1C3A46", "#2A5262"), pants=TIGHTS)),
    # Managers.
    "micromanager": person(
        "assets/sprites/enemies/micromanager.png", ENEMY_POSES, torso="suit", hair="short",
        palette=palette(skin=SKIN, hair=ramp("#1C1410", "#3B2F2A", "#56463E", "#6E5A50"), coat=SUIT_GREY,
                        shirt=WHITE_SHIRT, tie=ramp("#8A6A1E", "#D2A840"), pants=DARK_PANTS)),
    "excel_keeper": person(
        "assets/sprites/enemies/excel_keeper.png", ENEMY_POSES, torso="suit", hair="short", glasses="square",
        prop="sheet",
        palette=palette(skin=SKIN, hair=ramp("#3A2E24", "#6B5A4A", "#8A7862", "#A8967E"), coat=SUIT_GREEN,
                        shirt=WHITE_SHIRT, tie=ramp("#12502C", "#1E7A45"), pants=DARK_PANTS)),
    "micromanager_f": person(
        "assets/sprites/enemies/micromanager_f.png", ENEMY_POSES, torso="blazer_f", hair="bob", skirt="short",
        palette=palette(skin=SKIN, hair=ramp("#0C0A0A", "#1E1A18", "#342E2A", "#4A4240"), lips=["#B8404A"],
                        coat=SUIT_GREY, shirt=WHITE_SHIRT, skirt=ramp("#22252A", "#383C42", "#50555C"),
                        pants=TIGHTS)),
    "excel_keeper_f": person(
        "assets/sprites/enemies/excel_keeper_f.png", ENEMY_POSES, torso="blazer_f", hair="long", prop="sheet",
        palette=palette(skin=SKIN, hair=ramp("#7A5A2A", "#B08A48", "#D2AE66", "#EED08A"), lips=["#B8404A"],
                        coat=SUIT_GREEN, shirt=WHITE_SHIRT, pants=DARK_PANTS)),
    "micromanager_senior": person(
        "assets/sprites/enemies/micromanager_senior.png", ENEMY_POSES, torso="suit", hair="tied",
        hair_extra="bun", skirt="short", glasses="square",
        palette=palette(skin=SKIN, hair=ramp("#6E6E72", "#A2A2A8", "#C4C4CA", "#E2E2E6"), lips=["#A8384A"],
                        coat=ramp("#16171B", "#26282E", "#383B44", "#50545E"), shirt=WHITE_SHIRT,
                        tie=ramp("#4E2468", "#7A3FA0"), skirt=ramp("#121316", "#1E2024", "#2E3036"),
                        pants=TIGHTS)),
    # Training dummy: a cardboard cut-out of a manager.
    "training_dummy": person(
        "assets/sprites/props/training_dummy.png", ["idle0"], kind="dummy", torso="suit", hair="short",
        palette=palette(skin=SKIN, hair=ramp("#1C1410", "#3B2F2A", "#56463E", "#6E5A50"), coat=SUIT_GREY,
                        shirt=WHITE_SHIRT, tie=ramp("#8A6A1E", "#D2A840"), pants=DARK_PANTS)),
    # Silicon Valley icons (unnamed homages): frozen, idle0, idle1.
    "visionary": person(
        "assets/sprites/npc/visionary.png", None, kind="npc", torso="sweater", hair="short", beard="full",
        glasses="round",
        palette=palette(skin=SKIN, hair=ramp("#1A1A1A", "#303030", "#484848", "#5E5E5E"),
                        coat=ramp("#060606", "#141414", "#242424", "#343434"), pants=JEANS)),
    "hoodie_founder": person(
        "assets/sprites/npc/hoodie_founder.png", None, kind="npc", torso="hoodie", hair="short",
        palette=palette(skin=SKIN, hair=ramp("#2E1E10", "#6B4A2A", "#8A6440", "#A88058"),
                        coat=ramp("#4A4E54", "#6E737A", "#8A8F96", "#A6ABB2"),
                        shirt=ramp("#D8D8D8", "#EEEEEE"), pants=JEANS)),
    "pc_pioneer": person(
        "assets/sprites/npc/pc_pioneer.png", None, kind="npc", torso="sweater", hair="messy", glasses="big",
        palette=palette(skin=SKIN, hair=ramp("#6A5030", "#A08050", "#C0A070", "#DCC090"),
                        coat=ramp("#3E2A52", "#5E4478", "#7A5A9A", "#9678B8"),
                        pants=ramp("#3A3026", "#584A3C", "#6B5A4A"))),
    "garage_founder": person(
        "assets/sprites/npc/garage_founder.png", None, kind="npc", torso="work", hair="short", beard="long",
        palette=palette(skin=SKIN, hair=ramp("#2A1C12", "#5A4030", "#7A5A44", "#967258"),
                        coat=ramp("#8A7C5E", "#B0A27E", "#C8B890", "#DED0A8"),
                        shirt=ramp("#8A7C5E", "#9A8C6E"), pants=ramp("#2A3440", "#3E4C5A", "#4A5A6A"))),
    "rocket_founder": person(
        "assets/sprites/npc/rocket_founder.png", None, kind="npc", torso="leather", hair="short",
        palette=palette(skin=SKIN, hair=ramp("#101010", "#2A2A2A", "#3E3E3E", "#525252"),
                        coat=ramp("#1A1A1C", "#2E2E32", "#44444A", "#626268"),
                        shirt=ramp("#0E0E10", "#18181C"), pants=ramp("#0E0E10", "#1C1C20", "#2C2C32"))),
    "admiral_coder": person(
        "assets/sprites/npc/admiral_coder.png", None, kind="npc", torso="uniform", hair="bob", skirt="short",
        palette=palette(skin=SKIN, hair=ramp("#8A8A8E", "#B4B4B8", "#D0D0D4", "#E8E8EC"), lips=["#A8384A"],
                        coat=ramp("#0E1428", "#1E2A4A", "#2E3E68", "#465A8A"), shirt=WHITE_SHIRT,
                        skirt=ramp("#0E1428", "#1E2A4A", "#2E3E68"), pants=TIGHTS)),
    "first_programmer": person(
        "assets/sprites/npc/first_programmer.png", None, kind="npc", torso="dress", hair="tied",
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
