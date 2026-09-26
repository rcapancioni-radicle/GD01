#!/usr/bin/env bash
# Records the 30-second promo trailer (tools/trailer/trailer.tscn) with Movie Maker
# and encodes it for LinkedIn / YouTube (ffmpeg, H.264 + AAC):
#   build/trailer/radicle_trailer_16x9.mp4  1920x1080 (x5 pixel-perfect, bottom 8 game px cropped)
#   build/trailer/radicle_trailer_1x1.mp4   1080x1080 (centre crop, for the LinkedIn feed)
# The game SFX are recorded with the video; the music is one continuous track (zone A theme).
# Usage: tools/make_trailer.sh     (needs ffmpeg: brew install ffmpeg)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
FRAMES="$(mktemp -d)"
trap 'rm -rf "${FRAMES:?}"' EXIT
OUT="build/trailer"
mkdir -p "$OUT"
SECONDS_LONG=30
MUSIC="assets/audio/music/zone_a.wav"

godot --headless --path . --import >/dev/null 2>&1   # fresh translations and assets
record() { # frames-dir [square]
  mkdir -p "$1"
  godot --path . res://tools/trailer/trailer.tscn --write-movie "$1/f.png" --fixed-fps 60 \
    --quit-after $((SECONDS_LONG * 60)) -- ${2:-} >/dev/null 2>&1
}
echo "Recording 16:9 and 1:1 (a game window opens twice for ~40 s: don't touch it)..."
record "$FRAMES/wide"
record "$FRAMES/square" square

# Music: the zone A theme from where it gets going (the intro is very soft), in front;
# the SFX under it; loudness normalised for social platforms (-14 LUFS), stereo 44.1 kHz.
MUSIC_FROM=10
AUDIO="[2:a]aresample=44100,aformat=channel_layouts=stereo,atrim=${MUSIC_FROM}:$((MUSIC_FROM + SECONDS_LONG)),\
asetpts=PTS-STARTPTS,afade=t=in:d=0.3,afade=t=out:st=$((SECONDS_LONG - 2)):d=2[m];\
[1:a]aresample=44100,aformat=channel_layouts=stereo,volume=0.45[s];\
[m][s]amix=inputs=2:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=44100[a]"
encode() { # output video-filter frames-dir
  ffmpeg -loglevel error -y -framerate 60 -i "$3/f%08d.png" -i "$3/f.wav" -i "$MUSIC" \
    -filter_complex "[0:v]$2,format=yuv420p[v];$AUDIO" -map "[v]" -map "[a]" -t "$SECONDS_LONG" \
    -c:v libx264 -preset slow -crf 16 -profile:v high -c:a aac -b:a 192k -ar 44100 -ac 2 -movflags +faststart "$1"
}
encode "$OUT/radicle_trailer_16x9.mp4" "scale=1920:1120:flags=neighbor,crop=1920:1080:0:0" "$FRAMES/wide"
encode "$OUT/radicle_trailer_1x1.mp4" "scale=1920:1120:flags=neighbor,scale=-2:1080:flags=lanczos,crop=1080:1080" \
  "$FRAMES/square"
ls -lh "$OUT"
