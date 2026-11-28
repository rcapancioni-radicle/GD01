#!/usr/bin/env bash
# LinkedIn / Open Graph preview image of the web game (1200x627): a frame of the Legacy
# hall rendered by the game (no debug label), the logo and the claim in a band on top.
# Output: docs/promo/social_card.png (export.sh copies it next to the web build).
# Usage: tools/make_social_card.sh
set -euo pipefail
cd "$(dirname "$0")/.."
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
F=assets/fonts/PressStart2P-Regular.ttf
godot --path . res://tests/visual/legacy_demo.tscn --write-movie "$TMP/f.png" --fixed-fps 60 --quit-after 170 \
  -- --no-debug-hud >/dev/null 2>&1
mkdir -p docs/promo
magick -size 1200x627 xc:"#0E0A09" \( "$TMP/f00000160.png" -scale 300% \) -geometry +24-5 -composite \
  \( -size 1200x176 xc:"rgba(14,10,9,0.9)" \) -geometry +0+0 -composite \
  \( -size 1200x3 xc:"#AF2318" \) -geometry +0+176 -composite \
  \( assets/brand/radicle_logo_pixel_white.png -scale 200% \) -geometry +36+28 -composite \
  +antialias -font "$F" -fill "#FFFFFF" -pointsize 24 -annotate +468+64 "UN ARCADE SUL" \
  -annotate +468+100 "SOFTWARE GESTIONALE" \
  -fill "#F2C987" -pointsize 16 -annotate +468+142 "GIOCA NEL BROWSER - SFIDA I COLLEGHI" \
  -strip -define png:exclude-chunk=date,time "PNG24:docs/promo/social_card.png"
echo docs/promo/social_card.png
