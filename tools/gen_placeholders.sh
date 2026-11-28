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
# --- Props, pickups, projectiles, boss effects: hand-drawn (tools/pixelart/props.py)
python3 tools/pixelart/props.py >/dev/null
# Radicle marks on the walls, one look per theme (tools/pixelart/brand_marks.py)
python3 tools/pixelart/brand_marks.py >/dev/null

# --- Tiles: hand-drawn 16x16 atlas (tools/pixelart/tiles.py) ------------------
python3 tools/pixelart/tiles.py >/dev/null

# --- Level 1 props (decorations, terminal, cabinet, elevator, pickups) --------
mkdir -p assets/sprites/deco
# Store sign placeholder 48x32 (Radicle Store, M4)
magick -size 48x32 xc:none +antialias -fill "#1C2230" -draw "rectangle 0,0 47,31" -fill "$RADICLE_RED" -draw "rectangle 0,0 47,3" \
  -fill "$WHITE" -font assets/fonts/PressStart2P-Regular.ttf -pointsize 8 -gravity center -annotate +0+2 "STORE" \
  "PNG32:assets/sprites/deco/store_sign.png"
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
touch_button jump 36 -draw "polygon 18,8 10,19 15,19 15,27 21,27 21,19 26,19"
touch_button attack 36 -fill "#5C3A1E" -draw "rectangle 11,13 25,24" -fill "$RADICLE_RED" -draw "rectangle 11,17 25,18" -fill "#FFFFFFE0" -draw "rectangle 15,10 21,12"
touch_button dash 28 -draw "polygon 7,8 13,14 7,20" -draw "polygon 14,8 20,14 14,20"
touch_button special 24 -font assets/fonts/PressStart2P-Regular.ttf -pointsize 8 -gravity center -annotate +1+1 "DB"
touch_button pause 18 -draw "rectangle 6,5 7,12" -draw "rectangle 10,5 11,12"

# --- Backdrops: painted parallax layers (tools/pixelart/backdrops.py) ----------
python3 tools/pixelart/backdrops.py >/dev/null

# --- Brand: pixel logo + app icon -------------------------------------------
magick assets/brand/radicle_logo.png -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_pixel.png"
magick assets/brand/radicle_logo_white.png -resize 192x -channel A -threshold 50% +channel "PNG32:assets/brand/radicle_logo_pixel_white.png"
# Boot splash (web loading page and desktop start): the white logo on the dark brand ground.
magick -size 384x160 xc:"#0E0A09" assets/brand/radicle_logo_pixel_white.png -gravity center -geometry +0-8 -composite \
  "PNG32:assets/brand/boot_splash.png"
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
assets/sprites/projectiles/punch_card.png 8 8
assets/sprites/projectiles/charged_shot.png 32 16
assets/sprites/projectiles/charged_shot_big.png 48 24
assets/sprites/boss_fx/quote.png 12 10
assets/sprites/boss_fx/invoice.png 12 10
assets/sprites/boss_fx/package.png 12 12
assets/sprites/boss_fx/clause.png 16 32
assets/sprites/props/archive_bin.png 16 16
assets/sprites/deco/cabinet.png 24 32
assets/sprites/deco/commit_terminal.png 16 24
assets/sprites/deco/elevator.png 32 48
LIST

# Strip timestamps/metadata so regenerating produces byte-identical files (clean git diffs).
OUTPUTS=(assets/sprites/*/*.png assets/ui/touch/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/radicle_logo_pixel*.png assets/brand/boot_splash.png
         icon.png)
for f in "${OUTPUTS[@]}"; do
  magick "$f" -strip -define png:exclude-chunk=date,time "PNG32:$f"
done

echo "Placeholders generated:"
ls -1 assets/sprites/*/*.png assets/tiles/*.png assets/backgrounds/*.png assets/brand/*pixel*.png icon.png
