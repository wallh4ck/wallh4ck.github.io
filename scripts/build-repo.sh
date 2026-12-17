#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v dpkg-scanpackages >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y dpkg-dev curl jq
fi

API_ARGS=(-fsSL)
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  API_ARGS+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

RELEASE_JSON="$(curl "${API_ARGS[@]}" "https://api.github.com/repos/wallh4ck/Pulse/releases/latest")"
ASSET_URL="$(jq -r 'first(.assets[] | select(.name | test("^com\\.astro\\.pulse_.*_iphoneos-arm64\\.deb$")) | .browser_download_url) // empty' <<<"$RELEASE_JSON")"

if [[ -z "$ASSET_URL" ]]; then
  echo "No compatible Pulse .deb found in the latest release." >&2
  exit 1
fi

ASSET_NAME="$(basename "$ASSET_URL")"
rm -rf debs _site
mkdir -p debs _site
curl -fL "$ASSET_URL" -o "debs/$ASSET_NAME"

PACKAGE_ID="$(dpkg-deb -f "debs/$ASSET_NAME" Package)"
PACKAGE_VERSION="$(dpkg-deb -f "debs/$ASSET_NAME" Version)"
PACKAGE_ARCH="$(dpkg-deb -f "debs/$ASSET_NAME" Architecture)"
if [[ "$PACKAGE_ID" != "com.astro.pulse" || "$PACKAGE_ARCH" != "iphoneos-arm64" ]]; then
  echo "Unexpected package metadata: $PACKAGE_ID $PACKAGE_VERSION $PACKAGE_ARCH" >&2
  exit 1
fi

dpkg-scanpackages -m debs > Packages
awk '
  { print }
  /^Package: com\.astro\.pulse$/ {
    print "Icon: https://files.catbox.moe/72t506.jpg"
    print "Depiction: https://wallh4ck.github.io/depictions/com.astro.pulse/"
    print "SileoDepiction: https://wallh4ck.github.io/depictions/com.astro.pulse/sileo.json"
  }
' Packages > Packages.tmp
mv Packages.tmp Packages
gzip -9 -c Packages > Packages.gz
bzip2 -9 -c Packages > Packages.bz2

curl -fL \
  "https://files.catbox.moe/72t506.jpg" \
  -o CydiaIcon.png

cp index.html Release Packages Packages.gz Packages.bz2 CydiaIcon.png _site/
cp -R debs depictions _site/
touch _site/.nojekyll

python3 - "$PACKAGE_VERSION" "$ASSET_NAME" <<'PY'
from pathlib import Path
import json
import sys

version, asset_name = sys.argv[1:]
paths = [
    Path("_site/index.html"),
    Path("_site/depictions/com.astro.pulse/index.html"),
    Path("_site/depictions/com.astro.pulse/sileo.json"),
]
old_asset = "com.astro.pulse_1.1.1_iphoneos-arm64.deb"
for path in paths:
    text = path.read_text()
    text = text.replace(old_asset, asset_name).replace("1.1.1", version)
    path.write_text(text)
json.loads(paths[-1].read_text())
PY

echo "Built $PACKAGE_ID $PACKAGE_VERSION ($PACKAGE_ARCH)"
find _site -maxdepth 3 -type f -print | sort
