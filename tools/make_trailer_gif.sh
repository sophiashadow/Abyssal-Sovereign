#!/usr/bin/env sh
# Cut a 30-45s itch.io/Reddit trailer GIF from a raw OBS recording.
# Usage: tools/make_trailer_gif.sh INPUT.mp4 OUTPUT.gif [START_SECONDS] [DURATION_SECONDS]
set -eu

IN="${1:?usage: make_trailer_gif.sh INPUT.mp4 OUTPUT.gif [START] [DURATION]}"
OUT="${2:?usage: make_trailer_gif.sh INPUT.mp4 OUTPUT.gif [START] [DURATION]}"
START="${3:-0}"
DURATION="${4:-40}"
[ -f "$IN" ] || { echo "Input not found: $IN" >&2; exit 2; }
command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg not found" >&2; exit 2; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT INT TERM

# Single-pass palette: 12 fps / 800 px keeps a 40s clip near 8 MB (itch/Reddit friendly).
ffmpeg -y -v error -ss "$START" -t "$DURATION" -i "$IN" -an \
  -vf "fps=12,scale=800:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=96[p];[b][p]paletteuse=dither=bayer:bayer_scale=2" \
  -loop 0 "$OUT"

BYTES=$(wc -c < "$OUT")
echo "Wrote $OUT ($((BYTES / 1024)) KB) from ${DURATION}s starting at ${START}s."
