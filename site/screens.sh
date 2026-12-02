#!/usr/bin/env bash
# Copies the app screens the landing page shows from the iPhone renders in
# tool/screenshots/out/devices/ (run flutter test tool/screenshots
# --update-goldens first) into site/static/screens/ as WebP, in Indonesian
# and English; the Arabic and Malay pages use the English ones. Needs cwebp
# (brew install webp). The output is committed, since the Cloudflare build
# runs only Python.
#
# Quran flip frames come from tool/screenshots/quran_flip_frames_test.dart:
#   flutter test tool/screenshots/quran_flip_frames_test.dart --update-goldens
# Flip frames and the Dzikir chapter shot are composited into the real Apple
# iPhone / iPad bezel from store/bezels/ (tool/fetch_bezels.sh; git-ignored).
# Needs ffmpeg. Only the finished product shots are committed — never the
# Apple frame PNGs.
set -euo pipefail

cd "$(dirname "$0")/.."
src=tool/screenshots/out/devices
out=site/static/screens
bezels=store/bezels
mkdir -p "$out"

if [ ! -f "$bezels/screens.txt" ]; then
  echo "Missing $bezels: run tool/fetch_bezels.sh first." >&2
  exit 1
fi
if ! command -v ffmpeg >/dev/null; then
  echo "ffmpeg is required to frame product shots (brew install ffmpeg)." >&2
  exit 1
fi

# screen_geom <name> → "sx sy sw sh rTL rTR rBR rBL" from screens.txt.
screen_geom() {
  awk -v name="$1" '$1 == name {
    print $2, $3, $4, $5, $6, $7, $8, $9; exit
  }' "$bezels/screens.txt"
}

# frame_device <kind> <shot.png> <out.png>: place the shot in its Apple
# product bezel. The shot is clipped to the screen's corner radii first —
# without that, the cream rectangle pokes out past the device's outer
# squircle (same clip store/device.mjs applies with border-radius).
frame_device() {
  local kind="$1" shot="$2" dest="$3"
  local bezel="$bezels/$kind.png"
  local sx sy sw sh rtl rtr rbr rbl fw fh r
  read -r sx sy sw sh rtl rtr rbr rbl < <(screen_geom "$kind")
  # Mac uses a sentinel "huge" radius for square corners; treat like device.mjs.
  local min_side=$(( sw < sh ? sw : sh ))
  for v in rtl rtr rbr rbl; do
    if [ "${!v}" -gt $((min_side / 2)) ]; then printf -v "$v" '%s' 0; fi
  done
  # Apple iPhone/iPad frames use equal corners; one R keeps the geq simple.
  r=$rtl
  fw=$(sips -g pixelWidth "$bezel" 2>/dev/null | awk '/pixelWidth/ { print $2 }')
  fh=$(sips -g pixelHeight "$bezel" 2>/dev/null | awk '/pixelHeight/ { print $2 }')
  # Soft round-rect alpha: dx/dy are 0 on the straight edges, and the
  # distance to the corner centre elsewhere (anti-aliased near R).
  local round_a="if(lte(hypot(max(0\,max(${r}-X\,X-(W-${r})))\,max(0\,max(${r}-Y\,Y-(H-${r}))))\,${r}-0.75)\,255\,if(gte(hypot(max(0\,max(${r}-X\,X-(W-${r})))\,max(0\,max(${r}-Y\,Y-(H-${r}))))\,${r}+0.75)\,0\,clip(255*(${r}+0.75-hypot(max(0\,max(${r}-X\,X-(W-${r})))\,max(0\,max(${r}-Y\,Y-(H-${r})))))/1.5\,0\,255)))"
  ffmpeg -y -hide_banner -loglevel error \
    -f lavfi -i "color=c=0x00000000:s=${fw}x${fh}:d=1,format=rgba" \
    -i "$shot" \
    -i "$bezel" \
    -filter_complex \
    "[1:v]scale=${sw}:${sh}:flags=lanczos,format=rgba,\
geq=r='r(X\,Y)':g='g(X\,Y)':b='b(X\,Y)':a='${round_a}'[scr];\
[0:v][scr]overlay=${sx}:${sy}:format=auto[base];\
[base][2:v]overlay=0:0:format=auto" \
    -frames:v 1 "$dest"
}

tmp="$(mktemp -d)"
trap 'rm -rf -- "${tmp:?}"' EXIT

# Soft CSS phone chrome (border-radius) until leftover chapters get real frames.
for screen in quran; do
  for suffix in "" -id; do
    # 600 px wide shows sharp at the page's 300 px on 2x screens.
    cwebp -quiet -q 78 -resize 600 0 "$src/iphone/$screen$suffix.png" -o "$out/$screen$suffix.webp"
  done
done

# Dzikir counter steps: same Apple iPhone bezel as the Quran flip phones.
# Goldens from tool/screenshots/dzikir_count_frames_test.dart.
rm -f "$out"/dzikir-count-*.webp
for frame in $(seq 0 3); do
  for suffix in "" -id; do
    frame_device iphone \
      "$src/iphone/dzikir-count-$frame$suffix.png" \
      "$tmp/dzikir-count-$frame$suffix.png"
    # Framed iPhone is 1350×2760; 420 px wide matches Quran phone flips.
    cwebp -quiet -q 78 -resize 420 0 \
      "$tmp/dzikir-count-$frame$suffix.png" \
      -o "$out/dzikir-count-$frame$suffix.webp"
  done
done
# Still export a single framed still for any non-scrub callers.
cp "$out/dzikir-count-0.webp" "$out/dzikir.webp"
cp "$out/dzikir-count-0-id.webp" "$out/dzikir-id.webp"

# Qibla compass turn: same Apple iPhone bezel.
# Goldens from tool/screenshots/qibla_turn_frames_test.dart.
rm -f "$out"/qibla-turn-*.webp
for frame in $(seq 0 161); do
  for suffix in "" -id; do
    frame_device iphone \
      "$src/iphone/qibla-turn-$frame$suffix.png" \
      "$tmp/qibla-turn-$frame$suffix.png"
    cwebp -quiet -q 78 -resize 420 0 \
      "$tmp/qibla-turn-$frame$suffix.png" \
      -o "$out/qibla-turn-$frame$suffix.webp"
  done
done
cp "$out/qibla-turn-0.webp" "$out/qibla.webp"
cp "$out/qibla-turn-0-id.webp" "$out/qibla-id.webp"

# Fasting log day checks: same Apple iPhone bezel.
# Goldens from tool/screenshots/fasting_check_frames_test.dart.
rm -f "$out"/fasting-check-*.webp
for frame in $(seq 0 10); do
  for suffix in "" -id; do
    frame_device iphone \
      "$src/iphone/fasting-check-$frame$suffix.png" \
      "$tmp/fasting-check-$frame$suffix.png"
    cwebp -quiet -q 78 -resize 420 0 \
      "$tmp/fasting-check-$frame$suffix.png" \
      -o "$out/fasting-check-$frame$suffix.webp"
  done
done
# Still for non-scrub callers: the filled marketing state (frame 10).
cp "$out/fasting-check-10.webp" "$out/fasting.webp"
cp "$out/fasting-check-10-id.webp" "$out/fasting-id.webp"

# Real mushaf page-turn frames in iPhone + iPad product bezels.
# Drop older shorter sequences so stale frames cannot linger in dist.
rm -f "$out"/quran-flip-*.webp "$out"/quran-ipad-flip-*.webp
for frame in $(seq 0 80); do
  for suffix in "" -id; do
    frame_device iphone \
      "$src/iphone/quran-flip-$frame$suffix.png" \
      "$tmp/quran-flip-$frame$suffix.png"
    # Framed iPhone is 1350×2760; 420 px wide stays sharp at ~210 CSS px.
    cwebp -quiet -q 78 -resize 420 0 \
      "$tmp/quran-flip-$frame$suffix.png" \
      -o "$out/quran-flip-$frame$suffix.webp"

    frame_device ipad \
      "$src/ipad/quran-flip-$frame$suffix.png" \
      "$tmp/quran-ipad-flip-$frame$suffix.png"
    # Framed landscape iPad is 3000×2300; 640 px wide for the duo stage.
    cwebp -quiet -q 78 -resize 640 0 \
      "$tmp/quran-ipad-flip-$frame$suffix.png" \
      -o "$out/quran-ipad-flip-$frame$suffix.webp"
  done
done

du -ch "$out"/*.webp | tail -1
