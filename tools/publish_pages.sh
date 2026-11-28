#!/usr/bin/env bash
# Publishes the web build to GitHub Pages, in a public repository that holds ONLY the
# build (no sources). Exports with the final address (link preview), copies build/web,
# commits "Build <sha of GD01>" and pushes; Pages serves the main branch.
# Usage: tools/publish_pages.sh            (PAGES_REPO=owner/name to change the target)
set -euo pipefail
cd "$(dirname "$0")/.."
REPO="${PAGES_REPO:-rcapancioni-radicle/radicle-gioco}"
OWNER="${REPO%%/*}"; NAME="${REPO##*/}"
URL="https://${OWNER}.github.io/${NAME}/"
GAME_URL="$URL" tools/export.sh Web
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
git clone --quiet "https://github.com/${REPO}.git" "$TMP/site"
find "$TMP/site" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -R build/web/. "$TMP/site/"
touch "$TMP/site/.nojekyll"
cat > "$TMP/site/README.md" <<MD
# Radicle: Il Progetto

Un arcade anni '80 sul software gestionale, di [Radicle](https://radicle.it). Si gioca nel browser:
**${URL}**

Questo repository contiene solo la build web pubblicata.
MD
sha="$(git rev-parse --short HEAD)"
git -C "$TMP/site" add -A
if git -C "$TMP/site" diff --cached --quiet; then
  echo "Nothing new to publish."
else
  git -C "$TMP/site" commit --quiet -m "Build ${sha}"
  git -C "$TMP/site" push --quiet origin HEAD:main
fi
echo "Published: ${URL}"
