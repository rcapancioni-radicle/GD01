#!/usr/bin/env bash
# Generates placeholder pixel art with ImageMagick into assets/.
# Output is deterministic and meant to be replaced by final art that keeps the
# same frame size and layout (see assets/sprites/sprites.json).
#
# Usage: tools/gen_placeholders.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# --- Palette ---------------------------------------------------------------
RADICLE_RED="#AF2318"
DANGER="#FF9A3C"      # hurt tint: danger is orange/yellow, never Radicle red
SKIN="#E0A882"; SKIN_R="#D9A07E"; SKIN_A="#D29A74"
BLACK="#141414"; WHITE="#EEEEEE"; SHOES="#1A1A1A"; NONE="none"
INK="#0A0C12"         # 1px outline around sprites (readability on dark backdrops)
SHADE="#00000040"     # back-side shading (two-tone pixel art)
LIGHT="#FFFFFF33"     # small highlights

# --- Person renderer (32x48 base frame) ------------------------------------
# person OUT POSE SUIT SHIRT TIE SKIN HAIR BEARD GLASSES PANTS STYLE PROP
#   POSE : idle0 idle1 walk0..walk3 windup swing jump hurt tell crouch crouch_swing climb0 climb1
#   STYLE: jacket | shirt (no jacket, rolled sleeves + lanyard) | plain (sweater, t-shirt) | turtleneck
#   PROP : briefcase | sheet | none
#   Colors may be "none" to skip a feature (tie, beard, glasses).
person() {
  local out=$1 pose=$2 suit=$3 shirt=$4 tie=$5 skin=$6 hair=$7 beard=$8 glasses=$9
  local pants=${10} style=${11} prop=${12}
  local dy=0 lx=0 rx=0 legs_top=32 legs_bot=44 torso_bot=31 arm=down hurt=0 hooked=0 hl_row=2
  case $pose in
    idle1) dy=1 ;;
    walk0) lx=-2; rx=2 ;;
    walk1) lx=-1; rx=1; dy=1 ;;
    walk2) lx=2; rx=-2 ;;
    walk3) lx=1; rx=-1; dy=1 ;;
    windup) arm=up ;;
    swing) arm=forward ;;
    jump) legs_bot=40; arm=up ;;
    hurt) hurt=1; dy=1 ;;
    tell) arm=up ;;
    crouch) dy=10; legs_top=38; torso_bot=37; lx=-2; rx=2 ;;
    crouch_swing) dy=10; legs_top=38; torso_bot=37; lx=-2; rx=2; arm=forward ;;
    climb0) arm=up; lx=-2; rx=2 ;;
    climb1) arm=up; lx=2; rx=-2; dy=1 ;;
  esac
  # Roberto-style glasses hooked on the shirt unless in the "tell" pose.
  # "hooked2x:" = the same, but the worn glasses are drawn later at 2x (bosses).
  if [[ $glasses == hooked:* ]]; then
    if [[ $pose == tell || $pose == swing ]]; then glasses=${glasses#hooked:}; else hooked=1; glasses=none; fi
  elif [[ $glasses == hooked2x:* ]]; then
    if [[ $pose == tell || $pose == swing ]]; then glasses=none; else hooked=1; glasses=none; fi
  fi

  local a=(-size 32x48 xc:none +antialias)
  local y=$dy skirt=""
  if [[ $pants == skirt:* ]]; then skirt=${pants#skirt:}; pants="#2A2A30"; fi
  # Legs and shoes
  a+=(-fill "$pants" -draw "rectangle $((10+lx)),$legs_top $((15+lx)),$legs_bot")
  a+=(-fill "$pants" -draw "rectangle $((16+rx)),$legs_top $((21+rx)),$legs_bot")
  a+=(-fill "$SHOES" -draw "rectangle $((9+lx)),$((legs_bot+1)) $((15+lx)),$((legs_bot+3))")
  a+=(-fill "$SHOES" -draw "rectangle $((16+rx)),$((legs_bot+1)) $((22+rx)),$((legs_bot+3))")
  # Skirt over the (dark tights) legs
  [[ -n $skirt ]] && a+=(-fill "$skirt" -draw "polygon 9,$torso_bot 22,$torso_bot 23,$((torso_bot+7)) 8,$((torso_bot+7))")
  # Torso
  local torso=$suit; [[ $style != jacket ]] && torso=$shirt
  a+=(-fill "$torso" -draw "rectangle 9,$((15+y)) 22,$torso_bot")
  if [[ $style == jacket ]]; then
    a+=(-fill "$shirt" -draw "polygon 13,$((15+y)) 18,$((15+y)) 15,$((22+y))")
    [[ $tie != none ]] && a+=(-fill "$tie" -draw "rectangle 15,$((16+y)) 16,$((24+y))")
  elif [[ $style == shirt ]]; then
    # Lanyard + badge
    a+=(-stroke "$RADICLE_RED" -draw "line 12,$((15+y)) 15,$((24+y))" -draw "line 19,$((15+y)) 16,$((24+y))" -stroke none)
    a+=(-fill "$WHITE" -draw "rectangle 14,$((24+y)) 17,$((27+y))")
  fi
  [[ $hooked == 1 ]] && a+=(-fill "$BLACK" -draw "rectangle 14,$((19+y)) 17,$((20+y))")
  # Back arm
  local sleeve=$suit; [[ $style != jacket ]] && sleeve=$shirt
  a+=(-fill "$sleeve" -draw "rectangle 7,$((16+y)) 9,$((29+y))")
  [[ $style == shirt ]] && a+=(-fill "$skin" -draw "rectangle 7,$((24+y)) 9,$((29+y))")
  a+=(-fill "$skin" -draw "rectangle 7,$((30+y)) 9,$((31+y))")
  # Head
  a+=(-fill "$skin" -draw "rectangle 14,$((13+y)) 17,$((15+y))")
  a+=(-fill "$skin" -draw "rectangle 12,$((4+y)) 19,$((13+y))")
  local back_hair=""
  case $hair in
    ponytail:*|bob:*|long:*|bun:*) back_hair=${hair%%:*}; hair=${hair#*:} ;;
  esac
  if [[ -n $back_hair ]]; then
    a+=(-fill "$hair" -draw "rectangle 12,$((2+y)) 19,$((4+y))" -draw "rectangle 12,$((5+y)) 12,$((9+y))" -draw "rectangle 19,$((5+y)) 19,$((6+y))")
    case $back_hair in
      ponytail) a+=(-draw "rectangle 10,$((4+y)) 11,$((6+y))" -draw "rectangle 9,$((6+y)) 10,$((12+y))") ;;
      bob)      a+=(-draw "rectangle 11,$((4+y)) 11,$((12+y))" -draw "rectangle 12,$((10+y)) 12,$((12+y))" -draw "rectangle 19,$((7+y)) 19,$((11+y))") ;;
      long)     a+=(-draw "rectangle 10,$((4+y)) 11,$((17+y))" -draw "rectangle 12,$((10+y)) 12,$((16+y))") ;;
      bun)      a+=(-draw "rectangle 10,$((1+y)) 12,$((3+y))") ;;
    esac
    a+=(-fill "#B8625E" -draw "rectangle 16,$((11+y)) 17,$((11+y))")   # lips
  elif [[ $hair == short:* ]]; then
    # Short but full hair following a round skull: a dome narrowing to the top
    # (no square corners), down the sides, slightly high hairline in front.
    hair=${hair#short:}
    a+=(-fill none -draw "point 12,$((4+y))" -draw "point 19,$((4+y))" \
        -fill "$hair" -draw "rectangle 14,$((2+y)) 17,$((2+y))" -draw "rectangle 13,$((3+y)) 18,$((3+y))" \
        -draw "point 12,$((4+y))" -draw "point 19,$((4+y))" -draw "rectangle 13,$((4+y)) 13,$((4+y))" \
        -draw "rectangle 18,$((4+y)) 18,$((4+y))" -draw "rectangle 12,$((5+y)) 12,$((8+y))" -draw "point 19,$((5+y))")
    hl_row=3
  elif [[ $hair == buzz:* ]]; then
    # Buzz cut with a high hairline: a thin cap, short sideburns, bare temples.
    hair=${hair#buzz:}
    hl_row=3
    a+=(-fill "$hair" -draw "rectangle 13,$((3+y)) 18,$((3+y))" -draw "rectangle 12,$((5+y)) 12,$((7+y))" \
        -draw "rectangle 14,$((4+y)) 17,$((4+y))" -fill "$SHADE" -draw "rectangle 13,$((3+y)) 18,$((3+y))")
  elif [[ $hair == receding:* ]]; then
    # Receding hairline: thinner on top, bare temples (forehead shows at the corners).
    hair=${hair#receding:}
    a+=(-fill "$hair" -draw "rectangle 13,$((2+y)) 18,$((3+y))" -draw "rectangle 12,$((4+y)) 12,$((8+y))" \
        -draw "rectangle 15,$((4+y)) 16,$((4+y))")
  else
    a+=(-fill "$hair" -draw "rectangle 12,$((2+y)) 19,$((4+y))" -draw "rectangle 12,$((5+y)) 12,$((8+y))")
  fi
  [[ $style == turtleneck ]] && a+=(-fill "$shirt" -draw "rectangle 13,$((13+y)) 18,$((15+y))")
  if [[ $beard == short:* ]]; then
    # Short but full beard: a compact block on the jaw with the moustache, mouth visible.
    beard=${beard#short:}
    a+=(-fill "$beard" -draw "rectangle 12,$((10+y)) 19,$((13+y))" -draw "rectangle 13,$((14+y)) 18,$((14+y))" \
        -fill "$skin" -draw "rectangle 15,$((11+y)) 18,$((11+y))")
  elif [[ $beard == stubble:* ]]; then
    # Sparse beard: scattered pixels on the jaw, a light moustache.
    beard=${beard#stubble:}
    local st=(-fill "$beard")
    for (( by = 10; by <= 14; by++ )); do
      for (( bx = 12; bx <= 19; bx++ )); do
        (( (bx + by) % 2 == 0 && !(by == 11 && bx >= 15 && bx <= 18) && !(by == 10 && bx >= 14 && bx <= 17) )) && st+=(-draw "point $bx,$((by+y))")
      done
    done
    st+=(-draw "rectangle 15,$((10+y)) 18,$((10+y))" -fill "$skin" -draw "rectangle 15,$((11+y)) 18,$((11+y))")
    a+=("${st[@]}")
  elif [[ $beard != none ]]; then
    a+=(-fill "$beard" -draw "rectangle 12,$((10+y)) 19,$((14+y))" -fill "$skin" -draw "rectangle 15,$((11+y)) 18,$((11+y))")
  fi
  a+=(-fill "$BLACK" -draw "point 15,$((8+y))" -draw "point 18,$((8+y))")
  # Glasses as a real frame (not a mask): top bar, bridge and sides; clear lenses, eyes visible.
  [[ $glasses != none ]] && a+=(-fill "$glasses" -draw "rectangle 13,$((7+y)) 19,$((7+y))" \
                                -draw "point 13,$((8+y))" -draw "point 16,$((8+y))" -draw "point 19,$((8+y))" \
                                -fill "#CFE0EE" -draw "point 14,$((8+y))" -draw "point 17,$((8+y))" \
                                -fill "$BLACK" -draw "point 15,$((8+y))" -draw "point 18,$((8+y))")
  # Two-tone shading: the back side (left, the client faces right) is darker.
  a+=(-fill "$SHADE" -draw "rectangle 9,$((15+y)) 10,$torso_bot" \
      -draw "rectangle $((10+lx)),$legs_top $((11+lx)),$legs_bot" \
      -draw "rectangle 12,$((5+y)) 12,$((12+y))" \
      -fill "$LIGHT" -draw "rectangle 16,$((hl_row+y)) 18,$((hl_row+y))" -draw "rectangle 20,$((16+y)) 21,$((17+y))")
  # Front arm + prop
  local hand_x=22 prop_x=23 prop_y=29
  case $arm in
    down)
      a+=(-fill "$sleeve" -draw "rectangle 22,$((16+y)) 24,$((29+y))")
      [[ $style == shirt ]] && a+=(-fill "$skin" -draw "rectangle 22,$((24+y)) 24,$((29+y))")
      a+=(-fill "$skin" -draw "rectangle 22,$((30+y)) 24,$((31+y))")
      prop_x=22; prop_y=$((31+y)) ;;
    up)
      a+=(-fill "$sleeve" -draw "rectangle 22,$((6+y)) 24,$((17+y))")
      a+=(-fill "$skin" -draw "rectangle 22,$((4+y)) 24,$((5+y))")
      prop_x=21; prop_y=$((0+y)) ;;
    forward)
      a+=(-fill "$sleeve" -draw "rectangle 22,$((18+y)) 29,$((20+y))")
      a+=(-fill "$skin" -draw "rectangle 30,$((18+y)) 31,$((20+y))")
      prop_x=25; prop_y=$((21+y)) ;;
  esac
  case $prop in
    briefcase)
      a+=(-fill "#5C3A1E" -draw "rectangle $prop_x,$prop_y $((prop_x+6)),$((prop_y+5))")
      a+=(-fill "$RADICLE_RED" -draw "rectangle $prop_x,$((prop_y+2)) $((prop_x+6)),$((prop_y+2))") ;;
    sheet)
      a+=(-fill "#1E7A45" -draw "rectangle $prop_x,$prop_y $((prop_x+6)),$((prop_y+7))")
      a+=(-fill "#CFEBD9" -draw "rectangle $((prop_x+1)),$((prop_y+1)) $((prop_x+5)),$((prop_y+6))")
      a+=(-fill "#1E7A45" -draw "line $((prop_x+3)),$((prop_y+1)) $((prop_x+3)),$((prop_y+6))" \
                          -draw "line $((prop_x+1)),$((prop_y+3)) $((prop_x+5)),$((prop_y+3))") ;;
  esac
  [[ $hurt == 1 ]] && a+=(-fill "$DANGER" -colorize 40)
  magick "${a[@]}" "PNG32:$out"
}

# person_back OUT POSE SUIT SKIN HAIR PANTS  -> the character seen from behind on a ladder
#   POSE : climb0 | climb1 (arms and legs alternate)
#   HAIR : color, optionally "ponytail:" (the tail hangs on the back)
person_back() {
  local out=$1 pose=$2 suit=$3 skin=$4 hair=$5 pants=$6 tail=0 skirt=""
  [[ $hair == ponytail:* ]] && tail=1 && hair=${hair#ponytail:}
  if [[ $pants == skirt:* ]]; then skirt=${pants#skirt:}; pants="#2A2A30"; fi
  [[ $hair == *:* ]] && hair=${hair#*:}
  local la=4 ra=8 ll=44 rl=40   # arm tops and leg bottoms (climb0: left hand up, right foot up)
  [[ $pose == climb1 ]] && la=8 && ra=4 && ll=40 && rl=44
  local a=(-size 32x48 xc:none +antialias)
  # Legs and shoes
  a+=(-fill "$pants" -draw "rectangle 10,32 15,$ll" -draw "rectangle 16,32 21,$rl")
  a+=(-fill "$SHOES" -draw "rectangle 10,$((ll+1)) 15,$((ll+3))" -draw "rectangle 16,$((rl+1)) 21,$((rl+3))")
  [[ -n $skirt ]] && a+=(-fill "$skirt" -draw "polygon 9,31 22,31 23,38 8,38")
  # Back of the jacket with the vent, shoulders
  a+=(-fill "$suit" -draw "rectangle 9,15 22,31" -fill "$SHADE" -draw "rectangle 15,20 16,31" -draw "rectangle 9,15 10,31")
  # Arms raised to the rungs, hands on top
  a+=(-fill "$suit" -draw "rectangle 7,$la 9,17" -draw "rectangle 22,$ra 24,17")
  a+=(-fill "$skin" -draw "rectangle 7,$((la-2)) 9,$((la-1))" -draw "rectangle 22,$((ra-2)) 24,$((ra-1))")
  # Back of the head: all hair, neck and ears in skin
  a+=(-fill "$skin" -draw "rectangle 14,13 17,15" -draw "point 11,8" -draw "point 20,8")
  a+=(-fill "$hair" -draw "rectangle 12,3 19,12" -draw "rectangle 13,2 18,2" -fill "$SHADE" -draw "rectangle 12,4 12,12")
  a+=(-fill "$LIGHT" -draw "rectangle 15,3 17,3")
  [[ $tail == 1 ]] && a+=(-fill "$hair" -draw "rectangle 15,12 16,19" -draw "rectangle 14,13 17,14")
  magick "${a[@]}" "PNG32:$out"
}

# strip OUT FRAME...  -> horizontal sprite sheet
strip() { local out=$1; shift; magick "$@" +repage +append +repage "PNG32:$out"; }

# outline_sheet FILE FRAME_W FRAME_H: adds a 1px dark outline to every frame of a sheet
# (frame by frame, so outlines never bleed into the next frame).
outline_sheet() {
  local file=$1 fw=$2 fh=$3 frames=() w i
  w=$(magick identify -format "%w" "$file")
  for (( i = 0; i < w / fw; i++ )); do
    magick "$file" -crop "${fw}x${fh}+$((i*fw))+0" +repage \
      \( +clone -channel A -morphology Dilate Diamond:1 +channel -fill "$INK" -colorize 100 \) \
      +swap -compose over -composite "PNG32:$TMP/ol_$i.png"
    frames+=("$TMP/ol_$i.png")
  done
  strip "$file" "${frames[@]}"
}

mkdir -p assets/sprites/{player,enemies,bosses,npc,deco,pickups} assets/tiles assets/backgrounds assets/brand

# --- Player: the client ----------------------------------------------------
client() {
  if [[ $2 == climb* ]]; then person_back "$1" "$2" "#2B3A55" "$SKIN" "#4A3222" "#2B3A55"; return; fi
  person "$1" "$2" "#2B3A55" "$WHITE" "#3E6FB0" "$SKIN" "#4A3222" none none "#2B3A55" jacket briefcase
}
frames=()
for pose in idle0 idle1 walk0 walk1 walk2 walk3 windup swing jump hurt crouch crouch_swing climb0 climb1; do
  client "$TMP/client_$pose.png" $pose; frames+=("$TMP/client_$pose.png")
done
strip assets/sprites/player/client.png "${frames[@]}"

# --- Player: the client (woman) --------------------------------------------
client_f() {
  if [[ $2 == climb* ]]; then person_back "$1" "$2" "#2E4A5A" "$SKIN" "ponytail:#5A3522" "skirt:#24404E"; return; fi
  person "$1" "$2" "#2E4A5A" "$WHITE" none "$SKIN" "ponytail:#5A3522" none none "skirt:#24404E" jacket briefcase
}
frames=()
for pose in idle0 idle1 walk0 walk1 walk2 walk3 windup swing jump hurt crouch crouch_swing climb0 climb1; do
  client_f "$TMP/clientf_$pose.png" $pose; frames+=("$TMP/clientf_$pose.png")
done
strip assets/sprites/player/client_f.png "${frames[@]}"

# --- Enemies ---------------------------------------------------------------
enemy() { # id suit tie hair prop  -> frames: walk0-3, windup, swing, hurt
  local id=$1 suit=$2 tie=$3 hair=$4 prop=$5 f=()
  for pose in walk0 walk1 walk2 walk3 windup swing hurt; do
    person "$TMP/${id}_$pose.png" $pose "$suit" "$WHITE" "$tie" "$SKIN" "$hair" none none "#33363C" jacket "$prop"
    f+=("$TMP/${id}_$pose.png")
  done
  strip "assets/sprites/enemies/$id.png" "${f[@]}"
}
enemy micromanager "#5A5F66" "#C8A040" "#3B2F2A" none
enemy excel_keeper "#4D5B4A" "#1E7A45" "#6B5A4A" sheet
# Women managers and the senior Micromanager.
enemy_w() { # id suit tie hair pants prop
  local id=$1 f=()
  for pose in walk0 walk1 walk2 walk3 windup swing hurt; do
    person "$TMP/${id}_$pose.png" $pose "$2" "$WHITE" "$3" "$SKIN" "$4" none none "$5" jacket "$6"
    f+=("$TMP/${id}_$pose.png")
  done
  strip "assets/sprites/enemies/$id.png" "${f[@]}"
}
enemy_w micromanager_f "#5A5F66" "#C8A040" "bob:#1E1A18" "skirt:#44484E" none
enemy_w excel_keeper_f "#4D5B4A" "#1E7A45" "long:#C8A060" "#33363C" sheet
enemy_w micromanager_senior "#2E3036" "#7A3FA0" "bun:#B8B8B8" "skirt:#24262B" none

# Manager in Call: floating video-call window (32x32)
call_frame() { # out screen_color
  magick -size 32x32 xc:none \
    -fill "#1E2226" -draw "rectangle 2,2 29,25" \
    -fill "$2" -draw "rectangle 4,4 27,21" \
    -fill "#5A5F66" -draw "rectangle 9,16 22,21" \
    -fill "$SKIN" -draw "rectangle 13,8 18,15" \
    -fill "#3B2F2A" -draw "rectangle 13,7 18,8" \
    -fill "$BLACK" -draw "point 14,11" -draw "point 17,11" \
    -fill "#E0E0E0" -draw "rectangle 12,23 19,23" \
    "PNG32:$1"
}
call_frame_f() { # out screen_color: a woman on the call (long hair)
  call_frame "$1" "$2"
  magick "$1" +antialias -fill "#6B4A2A" -draw "rectangle 12,7 19,8" -draw "rectangle 11,8 12,16" -draw "rectangle 19,8 20,15" \
    -fill "#B8625E" -draw "rectangle 15,14 16,14" "PNG32:$1"
}
call_frame_f "$TMP/callf0.png" "#3A6EA5"
call_frame_f "$TMP/callf1.png" "#4A80BA"
magick "$TMP/callf1.png" -fill "$DANGER" -colorize 40 "PNG32:$TMP/callf2.png"
strip assets/sprites/enemies/manager_in_call_f.png "$TMP/callf0.png" "$TMP/callf1.png" "$TMP/callf2.png"
call_frame "$TMP/call0.png" "#3A6EA5"
call_frame "$TMP/call1.png" "#4A80BA"
magick "$TMP/call1.png" -fill "$DANGER" -colorize 40 "PNG32:$TMP/call2.png"
strip assets/sprites/enemies/manager_in_call.png "$TMP/call0.png" "$TMP/call1.png" "$TMP/call2.png"

# --- Bosses (drawn at 32x48, scaled x2 to 64x96) ---------------------------
boss() { # id suit shirt skin hair beard glasses pants style
  local id=$1 f=()
  for pose in idle0 idle1 tell swing hurt; do
    person "$TMP/${id}_$pose.png" $pose "$2" "$3" none "$4" "$5" "$6" "$7" "$8" "$9" none
    magick "$TMP/${id}_$pose.png" -scale 200% "PNG32:$TMP/${id}_${pose}_x2.png"
    if [[ $7 == hooked2x:* && ( $pose == tell || $pose == swing ) ]]; then
      # Thin frames at 2x: two lenses with a bridge, eyes visible through light lenses.
      magick "$TMP/${id}_${pose}_x2.png" +antialias -fill "#CFE0EE66" -stroke "#141414" -strokewidth 1 \
        -draw "rectangle 26,14 31,19" -draw "rectangle 34,14 39,19" -stroke none \
        -fill "#141414" -draw "rectangle 32,15 33,15" -draw "rectangle 24,15 25,15" \
        "PNG32:$TMP/${id}_${pose}_x2.png"
    fi
    f+=("$TMP/${id}_${pose}_x2.png")
  done
  strip "assets/sprites/bosses/$id.png" "${f[@]}"
}
# Angelo: light-blue shirt, rolled sleeves, clean-shaven, dark receding hair, no glasses, Radicle lanyard.
boss angelo "#8FB4E0" "#8FB4E0" "$SKIN_A" "receding:#231A14" none none "#3A3F4A" shirt
# Roberto: black blazer, open white shirt, salt-and-pepper beard, black glasses (hooked on shirt until the tell).
boss roberto "#151515" "#F0F0F0" "$SKIN_R" "short:#8C8C8C" "short:#9A9A9A" "hooked2x:#000000" "#202020" jacket

# --- Projectiles & props ------------------------------------------------------
mkdir -p assets/sprites/projectiles assets/sprites/props
# Business card (8x8, 2-frame spin): white card with the Radicle red stripe.
magick -size 8x8 xc:none -fill "$WHITE" -draw "rectangle 0,2 7,5" -fill "$RADICLE_RED" -draw "rectangle 0,2 1,5" "PNG32:$TMP/card0.png"
magick -size 8x8 xc:none -fill "$WHITE" -draw "rectangle 2,1 5,6" -fill "$RADICLE_RED" -draw "rectangle 2,1 5,2" "PNG32:$TMP/card1.png"
strip assets/sprites/projectiles/business_card.png "$TMP/card0.png" "$TMP/card1.png"
# Hazard (16x16, 2 frames): exposed cables, danger stripes + spark.
for i in 0 1; do
  spark="#FFF3A0"; [[ $i == 1 ]] && spark="$DANGER"
  magick -size 16x16 xc:none +antialias -fill "#2A2A2A" -draw "rectangle 0,10 15,15" \
    -fill "#F2C230" -draw "polygon 0,10 3,10 0,13" -draw "polygon 5,10 9,10 4,15 0,15" -draw "polygon 11,10 15,10 10,15 6,15" -draw "polygon 15,13 15,15 12,15" \
    -stroke "$DANGER" -draw "line 4,9 7,4" -draw "line 7,4 9,8" -draw "line 11,9 12,5" -stroke none \
    -fill "$spark" -draw "point 7,3" -draw "point 12,4" -draw "point $((5+i*4)),6" "PNG32:$TMP/hz$i.png"
done
strip assets/sprites/props/hazard.png "$TMP/hz0.png" "$TMP/hz1.png"
# Training dummy: cardboard cut-out of a manager on a wooden base (32x48, idle + hit).
person "$TMP/dummy_src.png" idle0 "#5A5F66" "$WHITE" "#C8A040" "$SKIN" "#3B2F2A" none none "#33363C" jacket none
magick "$TMP/dummy_src.png" -fill "#B08850" -colorize 55 -fill "#6B4A2A" -draw "rectangle 8,45 23,47" "PNG32:$TMP/dummy0.png"
magick "$TMP/dummy0.png" -fill white -colorize 70 "PNG32:$TMP/dummy1.png"
strip assets/sprites/props/training_dummy.png "$TMP/dummy0.png" "$TMP/dummy1.png"

# --- Pickups (10x10) and enemy projectiles -----------------------------------
mkdir -p assets/sprites/pickups
# Budget: gold coin, 4-frame spin (full, narrow, edge, narrow).
magick -size 10x10 xc:none +antialias -fill "#C98A1B" -draw "circle 4,4 4,0" -fill "#F2C230" -draw "circle 4,4 4,1" \
  -fill "#FFF3A0" -draw "rectangle 3,2 3,4" -fill "#C98A1B" -draw "rectangle 4,3 5,6" "PNG32:$TMP/coin0.png"
magick -size 10x10 xc:none +antialias -fill "#C98A1B" -draw "rectangle 2,0 6,9" -fill "#F2C230" -draw "rectangle 3,1 5,8" "PNG32:$TMP/coin1.png"
magick -size 10x10 xc:none +antialias -fill "#C98A1B" -draw "rectangle 4,0 5,9" "PNG32:$TMP/coin2.png"
strip assets/sprites/pickups/budget.png "$TMP/coin0.png" "$TMP/coin1.png" "$TMP/coin2.png" "$TMP/coin1.png"
# Record: a glowing database row (cyan cells), 2 frames glow.
for i in 0 1; do
  glow="#38C8E0"; [[ $i == 1 ]] && glow="#9FF0FF"
  magick -size 10x10 xc:none +antialias -fill "#1C2230" -draw "rectangle 0,2 9,7" -fill "$glow" \
    -draw "rectangle 1,3 2,6" -draw "rectangle 4,3 5,6" -draw "rectangle 7,3 8,6" -fill "$WHITE" -draw "point 1,3" "PNG32:$TMP/rec$i.png"
done
strip assets/sprites/pickups/record.png "$TMP/rec0.png" "$TMP/rec1.png"
# Patch: white capsule with a green plus (restores energy), 2 frames bob-shine.
for i in 0 1; do
  magick -size 10x10 xc:none +antialias -fill "#EEEEEE" -draw "roundrectangle 0,1 9,8 2,2" -fill "#2FA35A" \
    -draw "rectangle 4,2 5,7" -draw "rectangle 2,4 7,5" -fill "#FFFFFF" -draw "point $((1+i*6)),2" "PNG32:$TMP/patch$i.png"
done
strip assets/sprites/pickups/patch.png "$TMP/patch0.png" "$TMP/patch1.png"
# Excel sheet projectile (8x8, 2 frames tumbling).
magick -size 8x8 xc:none +antialias -fill "#1E7A45" -draw "rectangle 0,0 7,7" -fill "#CFEBD9" -draw "rectangle 1,1 6,6" \
  -fill "#1E7A45" -draw "line 3,1 3,6" -draw "line 1,3 6,3" "PNG32:$TMP/xl0.png"
magick -size 8x8 xc:none +antialias -fill "#1E7A45" -draw "polygon 3,0 7,3 4,7 0,4" -fill "#CFEBD9" -draw "polygon 3,1 6,3 4,6 1,4" "PNG32:$TMP/xl1.png"
strip assets/sprites/projectiles/excel_sheet.png "$TMP/xl0.png" "$TMP/xl1.png"

# --- Tiles (16x16 strip) -----------------------------------------------------
t=()
magick -size 16x16 xc:"#8C7B62" -fill "#A89878" -draw "rectangle 0,0 15,1" \
  -fill "#7A6B54" -draw "point 3,6" -draw "point 11,9" -draw "point 6,13" "PNG32:$TMP/t0.png"; t+=("$TMP/t0.png")  # floor_a
magick -size 16x16 xc:"#5B5F66" -fill "#4A4E54" -draw "rectangle 7,0 8,15" \
  -fill "#666B73" -draw "rectangle 0,0 15,0" "PNG32:$TMP/t1.png"; t+=("$TMP/t1.png")                              # wall_a
magick -size 16x16 xc:none -fill "#7A5A3A" -draw "rectangle 0,0 15,3" \
  -fill "#946E48" -draw "rectangle 0,0 15,0" "PNG32:$TMP/t2.png"; t+=("$TMP/t2.png")                              # platform_a (desk)
magick -size 16x16 xc:none -fill "#B0B4BA" -draw "rectangle 2,0 3,15" -draw "rectangle 12,0 13,15" \
  -draw "rectangle 4,3 11,3" -draw "rectangle 4,11 11,11" "PNG32:$TMP/t3.png"; t+=("$TMP/t3.png")                # ladder
magick -size 16x16 xc:"#34405A" -fill "#38C8E0" -draw "rectangle 0,0 15,0" \
  -fill "#3E4A66" -draw "rectangle 0,8 15,8" "PNG32:$TMP/t4.png"; t+=("$TMP/t4.png")                              # floor_b
magick -size 16x16 xc:"#3A4E6E" +antialias -fill "#4A6088" -draw "line 2,15 15,2" -draw "line 6,15 15,6" \
  "PNG32:$TMP/t5.png"; t+=("$TMP/t5.png")                                                                          # wall_b (glass)
magick -size 16x16 xc:none -fill "#2A2E36" -draw "rectangle 0,0 15,5" \
  -fill "#38C8E0" -draw "point 3,3" -fill "#5CE08A" -draw "point 6,3" -draw "point 12,3" "PNG32:$TMP/t6.png"; t+=("$TMP/t6.png")  # platform_b (rack)
magick -size 16x16 xc:none +antialias -stroke "$RADICLE_RED" -strokewidth 2 -fill none \
  -draw "line 8,0 8,9" -draw "line 8,9 3,15" -draw "line 8,9 13,15" "PNG32:$TMP/t7.png"; t+=("$TMP/t7.png")    # root_b
strip "$TMP/tiles_row0.png" "${t[@]}"
# Row 1: themed tiles for level 1 (lobby, open space, archive).
t=()
magick -size 16x16 xc:"#9AA0A8" +antialias -fill "#B4BAC2" -draw "rectangle 0,0 15,1" -fill "#8A9098" \
  -draw "line 2,6 7,9" -draw "line 9,12 14,10" "PNG32:$TMP/u0.png"; t+=("$TMP/u0.png")                          # floor_lobby (marble)
magick -size 16x16 xc:"#6E7480" +antialias -fill "#7C828E" -draw "rectangle 0,0 15,0" -fill "#5E636E" \
  -draw "rectangle 0,7 15,8" "PNG32:$TMP/u1.png"; t+=("$TMP/u1.png")                                            # wall_lobby
magick -size 16x16 xc:none +antialias -fill "#8A8F96" -draw "rectangle 0,0 15,3" -fill "#A6ABB2" -draw "rectangle 0,0 15,0" \
  -fill "#5E636E" -draw "rectangle 1,4 1,15" -draw "rectangle 14,4 14,15" "PNG32:$TMP/u2.png"; t+=("$TMP/u2.png") # shelf (one-way)
magick -size 16x16 xc:"#A07A4A" +antialias -fill "#8A6638" -draw "rectangle 0,7 15,8" -draw "rectangle 7,0 8,15" \
  -fill "#C8A070" -draw "rectangle 0,0 15,0" -fill "#E8E0D0" -draw "rectangle 10,2 13,4" "PNG32:$TMP/u3.png"; t+=("$TMP/u3.png")  # boxes (solid)
magick -size 16x16 xc:"#5A5A58" +antialias -fill "#6E6E6A" -draw "rectangle 0,0 15,1" -fill "#4A4A48" \
  -draw "line 3,5 6,9" -draw "line 6,9 5,13" "PNG32:$TMP/u4.png"; t+=("$TMP/u4.png")                            # floor_archive (concrete)
magick -size 16x16 xc:"#404242" +antialias -fill "#363838" -draw "rectangle 0,0 0,15" -draw "rectangle 0,15 15,15" \
  -fill "#4A4C4C" -draw "point 5,5" -draw "point 11,10" "PNG32:$TMP/u5.png"; t+=("$TMP/u5.png")                 # wall_archive
magick -size 16x16 xc:"#3A4250" +antialias -fill "#4A5264" -draw "rectangle 0,0 15,1" -fill "#323946" \
  -draw "point 3,6" -draw "point 9,4" -draw "point 13,11" -draw "point 6,12" "PNG32:$TMP/u6.png"; t+=("$TMP/u6.png")  # floor_office (carpet)
magick -size 16x16 xc:none +antialias -fill "#9FB4C866" -draw "rectangle 1,0 14,15" -fill "#C8D8E8AA" \
  -draw "rectangle 1,0 14,0" -draw "line 3,13 12,3" "PNG32:$TMP/u7.png"; t+=("$TMP/u7.png")                      # glass partition (deco)
strip "$TMP/tiles_row1.png" "${t[@]}"
magick "$TMP/tiles_row0.png" "$TMP/tiles_row1.png" +repage -append "PNG32:assets/tiles/office_tiles.png"

# --- Level 1 props (decorations, terminal, cabinet, elevator, pickups) --------
mkdir -p assets/sprites/deco
# Potted plant 16x24
magick -size 16x24 xc:none +antialias -fill "#6B4A2A" -draw "rectangle 4,17 11,23" -fill "#2F7A45" \
  -draw "circle 8,10 8,3" -fill "#3E9A58" -draw "circle 6,8 6,4" -draw "circle 11,11 11,7" "PNG32:assets/sprites/deco/plant.png"
# Desk monitor 16x16 (screen glows)
magick -size 16x16 xc:none +antialias -fill "#202428" -draw "rectangle 1,2 14,11" -fill "#38C8E0" -draw "rectangle 2,3 13,10" \
  -fill "#9FF0FF" -draw "rectangle 3,4 8,4" -draw "rectangle 3,6 11,6" -draw "rectangle 3,8 6,8" \
  -fill "#202428" -draw "rectangle 7,12 8,14" -draw "rectangle 4,15 11,15" "PNG32:assets/sprites/deco/monitor.png"
# Filing cabinet 16x24
magick -size 16x24 xc:none +antialias -fill "#7A8088" -draw "rectangle 1,0 14,23" -fill "#6A7078" \
  -draw "rectangle 2,7 13,7" -draw "rectangle 2,15 13,15" -fill "#C8CCD0" -draw "rectangle 6,3 9,3" \
  -draw "rectangle 6,11 9,11" -draw "rectangle 6,19 9,19" "PNG32:assets/sprites/deco/filing_cabinet.png"
# Ceiling neon lamp 16x6
magick -size 16x6 xc:none +antialias -fill "#303438" -draw "rectangle 0,0 15,1" -fill "#F4F8FF" -draw "rectangle 1,2 14,4" \
  "PNG32:assets/sprites/deco/neon.png"
# Store sign placeholder 48x32 (Radicle Store, M4)
magick -size 48x32 xc:none +antialias -fill "#1C2230" -draw "rectangle 0,0 47,31" -fill "$RADICLE_RED" -draw "rectangle 0,0 47,3" \
  -fill "$WHITE" -font assets/fonts/PressStart2P-Regular.ttf -pointsize 8 -gravity center -annotate +0+2 "STORE" \
  "PNG32:assets/sprites/deco/store_sign.png"
# COMMIT terminal 16x24: frame 0 idle (grey screen), frame 1 committed (Radicle red + tick)
for i in 0 1; do
  screen="#3A4250"; mark="#5A6272"; [[ $i == 1 ]] && screen="$RADICLE_RED" && mark="$WHITE"
  magick -size 16x24 xc:none +antialias -fill "#2A2E36" -draw "rectangle 3,0 12,23" -fill "#1C2026" -draw "rectangle 2,20 13,23" \
    -fill "$screen" -draw "rectangle 4,2 11,9" -fill "$mark" -draw "line 5,6 7,8" -draw "line 7,8 10,3" \
    -fill "#5CE08A" -draw "point 5,13" -fill "#38C8E0" -draw "point 8,13" "PNG32:$TMP/commit$i.png"
done
strip assets/sprites/deco/commit_terminal.png "$TMP/commit0.png" "$TMP/commit1.png"
# Locked cabinet 24x32: closed (red lock light) / open (empty)
magick -size 24x32 xc:none +antialias -fill "#5A6068" -draw "rectangle 0,0 23,31" -fill "#6E747C" -draw "rectangle 2,2 11,29" -draw "rectangle 12,2 21,29" \
  -fill "#FF9A3C" -draw "rectangle 10,14 13,17" "PNG32:$TMP/cab0.png"
magick -size 24x32 xc:none +antialias -fill "#5A6068" -draw "rectangle 0,0 23,31" -fill "#1C2026" -draw "rectangle 2,2 21,29" \
  -fill "#6E747C" -draw "rectangle 0,2 1,29" -draw "rectangle 22,2 23,29" -fill "#5CE08A" -draw "rectangle 10,14 13,17" "PNG32:$TMP/cab1.png"
strip assets/sprites/deco/cabinet.png "$TMP/cab0.png" "$TMP/cab1.png"
# Elevator 32x48: doors with the Radicle stripe
magick -size 32x48 xc:none +antialias -fill "#2A2E36" -draw "rectangle 0,0 31,47" -fill "#8A8F96" -draw "rectangle 3,6 15,47" -draw "rectangle 16,6 28,47" \
  -fill "#6E747C" -draw "rectangle 15,6 16,47" -fill "$RADICLE_RED" -draw "rectangle 0,0 31,3" -fill "#5CE08A" -draw "rectangle 14,1 17,2" \
  "PNG32:assets/sprites/deco/elevator.png"
# Extra pickups: badge (key), extension (+time), backup (extra life)
for i in 0 1; do
  shine="#FFFFFF"; [[ $i == 1 ]] && shine="#DDDDDD"
  magick -size 10x10 xc:none +antialias -stroke "$RADICLE_RED" -draw "line 2,0 4,3" -draw "line 7,0 5,3" -stroke none \
    -fill "$WHITE" -draw "rectangle 1,3 8,9" -fill "$RADICLE_RED" -draw "rectangle 1,3 8,4" -fill "#3A4250" -draw "rectangle 2,6 4,8" \
    -fill "$shine" -draw "point 7,6" "PNG32:$TMP/badge$i.png"
  magick -size 10x10 xc:none +antialias -fill "#F2C230" -draw "rectangle 1,0 8,1" -draw "rectangle 1,8 8,9" -fill "#9FB4C8" \
    -draw "polygon 2,2 7,2 5,5 7,7 2,7 4,5" -fill "#FFF3A0" -draw "rectangle 4,$((3+i*2)) 5,$((4+i*2))" "PNG32:$TMP/ext$i.png"
  magick -size 10x10 xc:none +antialias -fill "#1C2230" -draw "rectangle 0,0 9,9" -fill "$WHITE" -draw "rectangle 2,0 7,3" \
    -fill "$RADICLE_RED" -draw "rectangle 2,5 7,9" -fill "$shine" -draw "rectangle 3,6 3,8" -draw "rectangle 4,6 5,6" -draw "rectangle 4,7 4,7" "PNG32:$TMP/bkp$i.png"
done
strip assets/sprites/pickups/badge.png "$TMP/badge0.png" "$TMP/badge1.png"
strip assets/sprites/pickups/extension.png "$TMP/ext0.png" "$TMP/ext1.png"
strip assets/sprites/pickups/backup.png "$TMP/bkp0.png" "$TMP/bkp1.png"

# --- M5: boss arenas ------------------------------------------------------------
# The Database: big cylinder (64x112) with cyan rings, red roots at the base. 2 frames (pulse).
for i in 0 1; do
  ring="#38C8E0"; [[ $i == 1 ]] && ring="#9FF0FF"
  magick -size 64x112 xc:none +antialias \
    -fill "#1C2230" -draw "rectangle 6,12 57,92" -draw "ellipse 32,92 26,8 0,360" \
    -fill "#2A3448" -draw "ellipse 32,12 26,8 0,360" -fill "#3A4660" -draw "ellipse 32,12 20,5 0,360" \
    -fill none -stroke "$ring" -draw "arc 6,28 58,44 0,180" -draw "arc 6,48 58,64 0,180" -draw "arc 6,68 58,84 0,180" \
    -stroke "$RADICLE_RED" -strokewidth 2 -draw "line 32,98 32,106" -draw "line 32,104 20,111" -draw "line 32,104 44,111" \
    -draw "line 20,98 12,110" -draw "line 44,98 52,110" -stroke none \
    -fill "$ring" -draw "point 14,20" -draw "point 18,20" -draw "point 22,20" "PNG32:$TMP/db$i.png"
done
strip assets/sprites/deco/database.png "$TMP/db0.png" "$TMP/db1.png"
mkdir -p assets/sprites/boss_fx
# Preventivo (quote) 12x10 and fattura (invoice, red stamp) 12x10
magick -size 12x10 xc:none +antialias -fill "$WHITE" -draw "rectangle 1,0 10,9" -fill "#9FB4C8" \
  -draw "rectangle 3,2 8,2" -draw "rectangle 3,4 8,4" -fill "#2FA35A" -draw "rectangle 6,6 8,8" "PNG32:assets/sprites/boss_fx/quote.png"
magick -size 12x10 xc:none +antialias -fill "$WHITE" -draw "rectangle 1,0 10,9" -fill "#9FB4C8" \
  -draw "rectangle 3,2 8,2" -fill "$DANGER" -draw "rectangle 3,5 9,8" -fill "$WHITE" -draw "point 5,6" -draw "point 7,7" "PNG32:assets/sprites/boss_fx/invoice.png"
# node_modules package 12x12 (cardboard box with a hex badge)
magick -size 12x12 xc:none +antialias -fill "#A07A4A" -draw "rectangle 0,1 11,11" -fill "#C8A070" -draw "rectangle 0,1 11,2" \
  -fill "#5CE08A" -draw "polygon 6,4 9,6 9,9 6,10 3,9 3,6" "PNG32:assets/sprites/boss_fx/package.png"
# Contract clause: a parchment barrier 16x32 (destructible)
magick -size 16x32 xc:none +antialias -fill "#E8D8B0" -draw "rectangle 2,2 13,29" -fill "#C8B890" -draw "rectangle 1,0 14,3" -draw "rectangle 1,28 14,31" \
  -fill "#6B5A4A" -draw "rectangle 4,7 11,7" -draw "rectangle 4,11 11,11" -draw "rectangle 4,15 9,15" -draw "rectangle 4,19 11,19" \
  -fill "$RADICLE_RED" -draw "circle 10,24 10,22" "PNG32:assets/sprites/boss_fx/clause.png"

# --- Silicon Valley icons (unnamed homages), 32x48: frozen, idle0, idle1 ---------
npc() { # id shirt pants skin hair beard glasses style
  local id=$1 f=()
  person "$TMP/${id}_i0.png" idle0 "$2" "$2" none "$4" "$5" "$6" "$7" "$3" "$8" none
  person "$TMP/${id}_i1.png" idle1 "$2" "$2" none "$4" "$5" "$6" "$7" "$3" "$8" none
  # Frozen "in a meeting": desaturated, cold blue, inside a glass box.
  magick "$TMP/${id}_i0.png" -modulate 100,15 -fill "#6A8AB8" -colorize 35 \
    -fill "#9FB4C84D" -stroke "#C8D8E8" -draw "rectangle 4,0 27,47" -stroke none "PNG32:$TMP/${id}_fz.png"
  strip "assets/sprites/npc/$id.png" "$TMP/${id}_fz.png" "$TMP/${id}_i0.png" "$TMP/${id}_i1.png"
}
npc visionary      "#141414" "#3E5C8A" "$SKIN" "#3A3A3A" "#4A4A4A" "#202020" turtleneck   # black turtleneck, jeans, round glasses
npc hoodie_founder "#8A8F96" "#3E5C8A" "$SKIN" "#6B4A2A" none      none      plain        # grey hoodie, jeans
npc pc_pioneer     "#7A5A9A" "#6B5A4A" "$SKIN" "#A08050" none      "#303030" plain        # sweater, big glasses
npc garage_founder "#C8B890" "#4A5A6A" "$SKIN" "#5A4030" "#5A4030" none      plain        # beige shirt, full beard
npc rocket_founder "#444444" "#202020" "$SKIN" "#2A2A2A" none      none      jacket       # leather jacket over a t-shirt
npc admiral_coder  "#1E2A4A" "skirt:#1E2A4A" "$SKIN" "bob:#C8C8C8" none none      jacket       # navy uniform, grey bob
npc first_programmer "#5A3A6A" "skirt:#5A3A6A" "$SKIN" "bun:#2A1E18" none none    plain        # 19th-century dress, hair in a bun

# --- Touch controls (mobile): translucent round buttons, normal + pressed ------
mkdir -p assets/ui/touch
touch_button() { # name size glyph-draw-args...
  local name=$1 size=$2; shift 2
  local r=$(( size / 2 - 1 )) c=$(( size / 2 ))
  for state in normal pressed; do
    local fill="#FFFFFF30" ring="#FFFFFFA0"
    [[ $state == pressed ]] && fill="#FFFFFF80" && ring="#FFFFFFFF"
    magick -size ${size}x${size} xc:none +antialias -fill "$fill" -stroke "$ring" -strokewidth 1 \
      -draw "circle $c,$c $c,$((c - r))" -stroke none -fill "#FFFFFFE0" "$@" "PNG32:assets/ui/touch/${name}_${state}.png"
  done
}
touch_button left 22 -draw "polygon 7,11 13,6 13,16"
touch_button right 22 -draw "polygon 15,11 9,6 9,16"
touch_button up 22 -draw "polygon 11,6 6,13 16,13"
touch_button down 22 -draw "polygon 11,16 6,9 16,9"
touch_button jump 30 -draw "polygon 15,7 8,16 12,16 12,22 18,22 18,16 22,16"
touch_button attack 30 -fill "#5C3A1E" -draw "rectangle 9,11 21,20" -fill "$RADICLE_RED" -draw "rectangle 9,14 21,15" -fill "#FFFFFFE0" -draw "rectangle 13,8 17,10"
touch_button special 24 -font assets/fonts/PressStart2P-Regular.ttf -pointsize 8 -gravity center -annotate +1+1 "DB"
touch_button pause 18 -draw "rectangle 6,5 7,12" -draw "rectangle 10,5 11,12"

# --- Background: night skyline (384x224) -------------------------------------
RANDOM=42
sky=(-size 384x224 gradient:"#1A2A4E"-"#4A5A86")
x=0
while (( x < 384 )); do
  w=$(( 24 + RANDOM % 32 )); h=$(( 60 + RANDOM % 110 ))
  sky+=(-fill "#26345A" -draw "rectangle $x,$((224-h)) $((x+w-2)),223")
  for (( wy = 224-h+6; wy < 218; wy += 8 )); do
    for (( wx = x+3; wx < x+w-4; wx += 6 )); do
      (( RANDOM % 4 == 0 )) && sky+=(-fill "#F2DA8A" -draw "rectangle $wx,$wy $((wx+1)),$((wy+2))")
    done
  done
  x=$(( x + w ))
done
magick "${sky[@]}" "PNG32:assets/backgrounds/skyline_far.png"

# Mid city layer: closer, bigger buildings with lit floors (transparent sky).
RANDOM=7
mid=(-size 384x224 xc:none)
x=0
while (( x < 384 )); do
  w=$(( 40 + RANDOM % 40 )); h=$(( 90 + RANDOM % 90 ))
  mid+=(-fill "#2E3C62" -draw "rectangle $x,$((224-h)) $((x+w-3)),223")
  for (( wy = 224-h+8; wy < 216; wy += 10 )); do
    (( RANDOM % 3 == 0 )) && mid+=(-fill "#8A9AC0" -draw "rectangle $((x+3)),$wy $((x+w-6)),$((wy+3))")
  done
  x=$(( x + w ))
done
magick "${mid[@]}" "PNG32:assets/backgrounds/city_mid.png"

# Office windows: transparent panes with mullions, wall band at the bottom (skyline shows through).
win=(-size 384x224 xc:none +antialias -fill "#3A4458" -draw "rectangle 0,0 383,23" -draw "rectangle 0,176 383,223")
for (( i = 0; i < 384; i += 64 )); do win+=(-draw "rectangle $i,0 $((i+5)),223"); done
win+=(-fill "#4A5468" -draw "rectangle 0,176 383,178" -fill "#CFE0F01A" -draw "rectangle 6,24 383,175")
magick "${win[@]}" "PNG32:assets/backgrounds/windows_office.png"

# Archive (basement): opaque concrete wall with pipes.
arc=(-size 384x224 xc:"#46494B" +antialias -fill "#52565A")
for (( i = 0; i < 384; i += 48 )); do arc+=(-draw "rectangle $i,0 $((i+1)),223"); done
arc+=(-fill "#5E6266" -draw "rectangle 0,30 383,35" -draw "rectangle 0,44 383,47" -fill "#72767A" -draw "rectangle 0,30 383,30"
      -fill "#FF9A3C" -draw "rectangle 60,33 63,33" -draw "rectangle 250,33 253,33")
magick "${arc[@]}" "PNG32:assets/backgrounds/wall_archive.png"

# Radicle interior: dark glass with a red accent stripe and faint root lines.
rad=(-size 384x224 xc:"#34425E" +antialias -fill "#40506E")
for (( i = 0; i < 384; i += 96 )); do rad+=(-draw "rectangle $i,0 $((i+2)),223"); done
rad+=(-fill "$RADICLE_RED" -draw "rectangle 0,150 383,151" -fill none -stroke "#AF231866"
      -draw "line 192,0 192,60" -draw "line 192,60 160,100" -draw "line 192,60 224,100"
      -draw "line 160,100 150,140" -draw "line 224,100 238,140" -stroke none)
magick "${rad[@]}" "PNG32:assets/backgrounds/wall_radicle.png"

# --- Brand: pixel logo + app icon -------------------------------------------
magick assets/brand/radicle_logo.png -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_pixel.png"
magick assets/brand/radicle_logo_white.png -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_pixel_white.png"
# Title logo for dark backgrounds: white lettering, roots kept in Radicle red (letters end at y=152).
magick assets/brand/radicle_logo_white.png \( assets/brand/radicle_logo.png -crop 1170x212+0+152 +repage \) \
  -geometry +0+152 -composite -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_title.png"
magick -size 128x128 xc:"$RADICLE_RED" -font assets/fonts/PressStart2P-Regular.ttf -pointsize 72 \
  -fill white -gravity center -annotate +4+4 "R" "PNG32:icon.png"

# --- Outlines on characters, pickups and projectiles ---------------------------
while read -r f fw fh; do outline_sheet "$f" "$fw" "$fh"; done <<'LIST'
assets/sprites/player/client.png 32 48
assets/sprites/player/client_f.png 32 48
assets/sprites/enemies/micromanager_f.png 32 48
assets/sprites/enemies/excel_keeper_f.png 32 48
assets/sprites/enemies/micromanager_senior.png 32 48
assets/sprites/enemies/manager_in_call_f.png 32 32
assets/sprites/npc/admiral_coder.png 32 48
assets/sprites/npc/first_programmer.png 32 48
assets/sprites/enemies/micromanager.png 32 48
assets/sprites/enemies/excel_keeper.png 32 48
assets/sprites/enemies/manager_in_call.png 32 32
assets/sprites/bosses/angelo.png 64 96
assets/sprites/bosses/roberto.png 64 96
assets/sprites/props/training_dummy.png 32 48
assets/sprites/npc/visionary.png 32 48
assets/sprites/npc/hoodie_founder.png 32 48
assets/sprites/npc/pc_pioneer.png 32 48
assets/sprites/npc/garage_founder.png 32 48
assets/sprites/npc/rocket_founder.png 32 48
assets/sprites/pickups/budget.png 10 10
assets/sprites/pickups/record.png 10 10
assets/sprites/pickups/patch.png 10 10
assets/sprites/pickups/badge.png 10 10
assets/sprites/pickups/extension.png 10 10
assets/sprites/pickups/backup.png 10 10
assets/sprites/projectiles/business_card.png 8 8
assets/sprites/projectiles/excel_sheet.png 8 8
assets/sprites/boss_fx/quote.png 12 10
assets/sprites/boss_fx/invoice.png 12 10
assets/sprites/boss_fx/package.png 12 12
assets/sprites/boss_fx/clause.png 16 32
LIST

# Strip timestamps/metadata so regenerating produces byte-identical files (clean git diffs).
OUTPUTS=(assets/sprites/*/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/radicle_logo_pixel*.png
         assets/brand/radicle_logo_title.png icon.png)
for f in "${OUTPUTS[@]}"; do
  magick "$f" -strip -define png:exclude-chunk=date,time "PNG32:$f"
done

echo "Placeholders generated:"
ls -1 assets/sprites/*/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/*pixel*.png icon.png
