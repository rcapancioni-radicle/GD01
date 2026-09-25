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
SKIN="#E0A882"; BLACK="#141414"; WHITE="#EEEEEE"
INK="#0A0C12"         # 1px outline around sprites (readability on dark backdrops)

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

# --- People: hand-drawn parts composed by tools/pixelart/figures.py -----------
# (player, managers, bosses, Silicon Valley icons, training dummy; outlined there).
python3 tools/pixelart/figures.py >/dev/null

# --- Enemies ---------------------------------------------------------------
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

# --- Tiles: hand-drawn 16x16 atlas (tools/pixelart/tiles.py) ------------------
python3 tools/pixelart/tiles.py >/dev/null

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

# --- Backdrops: painted parallax layers (tools/pixelart/backdrops.py) ----------
python3 tools/pixelart/backdrops.py >/dev/null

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
assets/sprites/enemies/manager_in_call_f.png 32 32
assets/sprites/enemies/manager_in_call.png 32 32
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
OUTPUTS=(assets/sprites/*/*.png assets/ui/touch/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/radicle_logo_pixel*.png
         assets/brand/radicle_logo_title.png icon.png)
for f in "${OUTPUTS[@]}"; do
  magick "$f" -strip -define png:exclude-chunk=date,time "PNG32:$f"
done

echo "Placeholders generated:"
ls -1 assets/sprites/*/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/*pixel*.png icon.png
