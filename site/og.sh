#!/usr/bin/env bash
# Renders the 1200×630 Open Graph card at site/static/og.png with headless
# Chrome, from the Pixel prayer render and the bedug in the app icon. The
# PNG is committed: Cloudflare builds the site with Python only.
# Run from the project root: site/og.sh
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
SHOT="$ROOT/tool/screenshots/out/devices/pixel/prayer-id.png"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
OUT="$ROOT/site/static/og.png"
TMP="$(mktemp -d)"
trap 'rm -rf -- "${TMP:?}"' EXIT

if [ ! -f "$SHOT" ]; then
  echo "Missing $SHOT: run flutter test tool/screenshots --update-goldens first." >&2
  exit 1
fi
if [ ! -f store/bezels/pixel-back.png ]; then
  echo "Missing store/bezels: run tool/fetch_bezels.sh first." >&2
  exit 1
fi
if [ ! -x "$CHROME" ]; then
  echo "Google Chrome is required to render the Open Graph card." >&2
  exit 1
fi

FONTS="$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")/bin/cache/artifacts/material_fonts"
JAKARTA="$ROOT/assets/fonts/plus_jakarta_sans"
CHARACTER="$(sed -n '/<g transform="translate(512 520)/,/^  <\/g>$/p' assets/branding/icon.svg)"
PHONE="$(node store/device.mjs pixel "$SHOT" 278 590 light id "transform:rotate(4deg)")"

cat > "$TMP/page.html" <<EOF
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<style>
  @font-face{font-family:Roboto;src:url('file://$FONTS/Roboto-Regular.ttf')}
  @font-face{font-family:'Plus Jakarta Sans';font-weight:700;src:url('file://$JAKARTA/PlusJakartaSans-Bold.ttf')}
  @font-face{font-family:'Plus Jakarta Sans';font-weight:800;src:url('file://$JAKARTA/PlusJakartaSans-ExtraBold.ttf')}
  html,body{margin:0}
  body{
    width:1200px;height:630px;overflow:hidden;color:#fff;
    font-family:"Plus Jakarta Sans",system-ui,sans-serif;
    background:
      radial-gradient(circle at 88% 18%,#5cc7ba 0,transparent 42%),
      radial-gradient(circle at 8% 92%,#c99a3b55 0,transparent 38%),
      linear-gradient(160deg,#2a8c82,#1f7a5a 55%,#165c45);
  }
</style>
</head>
<body>
  <div style="display:flex;align-items:center;height:630px;padding:0 48px 0 80px;box-sizing:border-box">
    <div style="width:700px;flex:none">
      <svg viewBox="140 210 740 670" width="176" height="159">$CHARACTER</svg>
      <h1 style="margin:16px 0 0;font-size:96px;font-weight:800;letter-spacing:-1px;line-height:1">Bedug</h1>
      <p style="margin:16px 0 0;font-size:36px;font-weight:700;line-height:1.25;opacity:.95">Jadwal salat, kiblat,<br>dan Al-Qur'an</p>
    </div>
    <div style="flex:1;display:flex;justify-content:center;align-items:center;padding:12px 8px 12px 0">
      $PHONE
    </div>
  </div>
</body>
</html>
EOF

"$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
  --window-size=1200,630 --screenshot="$TMP/og.png" "file://$TMP/page.html" 2>/dev/null

# Drop the alpha channel; some scrapers flatten transparent PNGs poorly.
sips -s format jpeg -s formatOptions 92 "$TMP/og.png" --out "$TMP/og.jpg" >/dev/null
sips -s format png "$TMP/og.jpg" --out "$OUT" >/dev/null
sips -g pixelWidth -g pixelHeight "$OUT"
echo "Wrote $OUT"
