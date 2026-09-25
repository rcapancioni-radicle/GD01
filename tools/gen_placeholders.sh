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

# --- Person renderer (32x48 base frame) ------------------------------------
# person OUT POSE SUIT SHIRT TIE SKIN HAIR BEARD GLASSES PANTS STYLE PROP
#   POSE : idle0 idle1 walk0..walk3 windup swing jump hurt tell crouch crouch_swing climb0 climb1
#   STYLE: jacket | shirt (no jacket, rolled sleeves + lanyard)
#   PROP : briefcase | sheet | none
#   Colors may be "none" to skip a feature (tie, beard, glasses).
person() {
  local out=$1 pose=$2 suit=$3 shirt=$4 tie=$5 skin=$6 hair=$7 beard=$8 glasses=$9
  local pants=${10} style=${11} prop=${12}
  local dy=0 lx=0 rx=0 legs_top=32 legs_bot=44 torso_bot=31 arm=down hurt=0 hooked=0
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
  if [[ $glasses == hooked:* ]]; then
    if [[ $pose == tell || $pose == swing ]]; then glasses=${glasses#hooked:}; else hooked=1; glasses=none; fi
  fi

  local a=(-size 32x48 xc:none +antialias)
  local y=$dy
  # Legs and shoes
  a+=(-fill "$pants" -draw "rectangle $((10+lx)),$legs_top $((15+lx)),$legs_bot")
  a+=(-fill "$pants" -draw "rectangle $((16+rx)),$legs_top $((21+rx)),$legs_bot")
  a+=(-fill "$SHOES" -draw "rectangle $((9+lx)),$((legs_bot+1)) $((15+lx)),$((legs_bot+3))")
  a+=(-fill "$SHOES" -draw "rectangle $((16+rx)),$((legs_bot+1)) $((22+rx)),$((legs_bot+3))")
  # Torso
  local torso=$suit; [[ $style == shirt ]] && torso=$shirt
  a+=(-fill "$torso" -draw "rectangle 9,$((15+y)) 22,$torso_bot")
  if [[ $style == jacket ]]; then
    a+=(-fill "$shirt" -draw "polygon 13,$((15+y)) 18,$((15+y)) 15,$((22+y))")
    [[ $tie != none ]] && a+=(-fill "$tie" -draw "rectangle 15,$((16+y)) 16,$((24+y))")
  else
    # Lanyard + badge
    a+=(-stroke "$RADICLE_RED" -draw "line 12,$((15+y)) 15,$((24+y))" -draw "line 19,$((15+y)) 16,$((24+y))" -stroke none)
    a+=(-fill "$WHITE" -draw "rectangle 14,$((24+y)) 17,$((27+y))")
  fi
  [[ $hooked == 1 ]] && a+=(-fill "$BLACK" -draw "rectangle 14,$((19+y)) 17,$((20+y))")
  # Back arm
  local sleeve=$suit; [[ $style == shirt ]] && sleeve=$shirt
  a+=(-fill "$sleeve" -draw "rectangle 7,$((16+y)) 9,$((29+y))")
  [[ $style == shirt ]] && a+=(-fill "$skin" -draw "rectangle 7,$((24+y)) 9,$((29+y))")
  a+=(-fill "$skin" -draw "rectangle 7,$((30+y)) 9,$((31+y))")
  # Head
  a+=(-fill "$skin" -draw "rectangle 14,$((13+y)) 17,$((15+y))")
  a+=(-fill "$skin" -draw "rectangle 12,$((4+y)) 19,$((13+y))")
  a+=(-fill "$hair" -draw "rectangle 12,$((2+y)) 19,$((4+y))" -draw "rectangle 12,$((5+y)) 12,$((8+y))")
  [[ $beard != none ]] && a+=(-fill "$beard" -draw "rectangle 12,$((10+y)) 19,$((14+y))" \
                              -fill "$skin" -draw "rectangle 15,$((11+y)) 18,$((11+y))")
  a+=(-fill "$BLACK" -draw "point 15,$((8+y))" -draw "point 18,$((8+y))")
  [[ $glasses != none ]] && a+=(-fill "$glasses" -draw "rectangle 14,$((7+y)) 19,$((9+y))" \
                                -fill "#A9C3D8" -draw "point 15,$((8+y))" -draw "point 18,$((8+y))")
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

# strip OUT FRAME...  -> horizontal sprite sheet
strip() { local out=$1; shift; magick "$@" +repage +append +repage "PNG32:$out"; }

mkdir -p assets/sprites/{player,enemies,bosses} assets/tiles assets/backgrounds assets/brand

# --- Player: the client ----------------------------------------------------
client() { person "$1" "$2" "#2B3A55" "$WHITE" "#3E6FB0" "$SKIN" "#4A3222" none none "#2B3A55" jacket briefcase; }
frames=()
for pose in idle0 idle1 walk0 walk1 walk2 walk3 windup swing jump hurt crouch crouch_swing climb0 climb1; do
  client "$TMP/client_$pose.png" $pose; frames+=("$TMP/client_$pose.png")
done
strip assets/sprites/player/client.png "${frames[@]}"

# --- Enemies ---------------------------------------------------------------
enemy() { # id suit tie hair prop
  local id=$1 suit=$2 tie=$3 hair=$4 prop=$5 f=()
  for pose in walk0 walk2 swing hurt; do
    person "$TMP/${id}_$pose.png" $pose "$suit" "$WHITE" "$tie" "$SKIN" "$hair" none none "#33363C" jacket "$prop"
    f+=("$TMP/${id}_$pose.png")
  done
  strip "assets/sprites/enemies/$id.png" "${f[@]}"
}
enemy micromanager "#5A5F66" "#C8A040" "#3B2F2A" none
enemy excel_keeper "#4D5B4A" "#1E7A45" "#6B5A4A" sheet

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
    f+=("$TMP/${id}_${pose}_x2.png")
  done
  strip "assets/sprites/bosses/$id.png" "${f[@]}"
}
# Angelo: light-blue shirt, rolled sleeves, full dark beard, no glasses, Radicle lanyard.
boss angelo "#8FB4E0" "#8FB4E0" "$SKIN_A" "#231A14" "#2B211B" none "#3A3F4A" shirt
# Roberto: black blazer, open white shirt, salt-and-pepper beard, black glasses (hooked on shirt until the tell).
boss roberto "#151515" "#F0F0F0" "$SKIN_R" "#8C8C8C" "#9A9A9A" "hooked:#000000" "#202020" jacket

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
magick -size 16x16 xc:"#1C2230" -fill "#38C8E0" -draw "rectangle 0,0 15,0" \
  -fill "#242B3C" -draw "rectangle 0,8 15,8" "PNG32:$TMP/t4.png"; t+=("$TMP/t4.png")                              # floor_b
magick -size 16x16 xc:"#22324A" +antialias -fill "#2E4462" -draw "line 2,15 15,2" -draw "line 6,15 15,6" \
  "PNG32:$TMP/t5.png"; t+=("$TMP/t5.png")                                                                          # wall_b (glass)
magick -size 16x16 xc:none -fill "#2A2E36" -draw "rectangle 0,0 15,5" \
  -fill "#38C8E0" -draw "point 3,3" -fill "#5CE08A" -draw "point 6,3" -draw "point 12,3" "PNG32:$TMP/t6.png"; t+=("$TMP/t6.png")  # platform_b (rack)
magick -size 16x16 xc:none +antialias -stroke "$RADICLE_RED" -strokewidth 2 -fill none \
  -draw "line 8,0 8,9" -draw "line 8,9 3,15" -draw "line 8,9 13,15" "PNG32:$TMP/t7.png"; t+=("$TMP/t7.png")    # root_b
strip assets/tiles/office_tiles.png "${t[@]}"

# --- Background: night skyline (384x224) -------------------------------------
RANDOM=42
sky=(-size 384x224 gradient:"#070A14"-"#141C33")
x=0
while (( x < 384 )); do
  w=$(( 24 + RANDOM % 32 )); h=$(( 60 + RANDOM % 110 ))
  sky+=(-fill "#0E1528" -draw "rectangle $x,$((224-h)) $((x+w-2)),223")
  for (( wy = 224-h+6; wy < 218; wy += 8 )); do
    for (( wx = x+3; wx < x+w-4; wx += 6 )); do
      (( RANDOM % 4 == 0 )) && sky+=(-fill "#C9B26A" -draw "rectangle $wx,$wy $((wx+1)),$((wy+2))")
    done
  done
  x=$(( x + w ))
done
magick "${sky[@]}" "PNG32:assets/backgrounds/skyline_far.png"

# --- Brand: pixel logo + app icon -------------------------------------------
magick assets/brand/radicle_logo.png -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_pixel.png"
magick assets/brand/radicle_logo_white.png -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_pixel_white.png"
# Title logo for dark backgrounds: white lettering, roots kept in Radicle red (letters end at y=152).
magick assets/brand/radicle_logo_white.png \( assets/brand/radicle_logo.png -crop 1170x212+0+152 +repage \) \
  -geometry +0+152 -composite -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_title.png"
magick -size 128x128 xc:"$RADICLE_RED" -font assets/fonts/PressStart2P-Regular.ttf -pointsize 72 \
  -fill white -gravity center -annotate +4+4 "R" "PNG32:icon.png"

# Strip timestamps/metadata so regenerating produces byte-identical files (clean git diffs).
OUTPUTS=(assets/sprites/*/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/radicle_logo_pixel*.png
         assets/brand/radicle_logo_title.png icon.png)
for f in "${OUTPUTS[@]}"; do
  magick "$f" -strip -define png:exclude-chunk=date,time "PNG32:$f"
done

echo "Placeholders generated:"
ls -1 assets/sprites/*/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/*pixel*.png icon.png
