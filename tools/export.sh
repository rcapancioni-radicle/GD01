#!/usr/bin/env bash
# Exports the game with the presets in export_presets.cfg (tests, tools, docs and GUT excluded).
# Requires the Godot export templates for this engine version, installed once from the editor:
# Editor > Manage Export Templates > Download and Install.
# Usage: tools/export.sh [macOS|Windows|Linux|Web ...]   (default: all)
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="$(godot --version | sed -E 's/^([0-9]+\.[0-9]+(\.[0-9]+)?)\.([a-z]+).*/\1.\3/')"
TEMPLATES="$HOME/Library/Application Support/Godot/export_templates/$VERSION"
if [[ ! -d "$TEMPLATES" ]]; then
  echo "Export templates for $VERSION not found in: $TEMPLATES"
  echo "Install them from the Godot editor: Editor > Manage Export Templates > Download and Install."
  exit 1
fi
presets=("$@")
[[ ${#presets[@]} -eq 0 ]] && presets=(macOS Windows Linux Web)
godot --headless --path . --import >/dev/null 2>&1 || true
for preset in "${presets[@]}"; do
  out=$(awk -v name="$preset" -F'"' '/^name=/{n=$2} /^export_path=/{ if (n==name) print $2 }' export_presets.cfg)
  mkdir -p "$(dirname "$out")"
  echo "Exporting $preset -> $out"
  godot --headless --path . --export-release "$preset" "$out"
  if [[ "$preset" == "Web" ]]; then
    # Link preview (LinkedIn, Teams, WhatsApp): absolute image URL where the game is hosted.
    # GAME_URL overrides GameConfig.game_url (e.g. GAME_URL=https://example.org/gioco/).
    url="${GAME_URL:-$(sed -n 's/^game_url = "\(.*\)"$/\1/p' src/data/game_config.tres)}"
    url="${url:-https://rcapancioni-radicle.github.io/radicle-gioco/}"
    sed -i '' "s#__GAME_URL__#${url}#g" "$out"
    cp docs/promo/social_card.png "$(dirname "$out")/social_card.png"
    echo "Link preview: ${url}social_card.png"
  fi
done
