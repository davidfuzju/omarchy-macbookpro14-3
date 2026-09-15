#!/bin/bash
# Regenerate boot/picker/ (Apple Option-key picker label + icon). Run on macOS.
#
#   scripts/make-boot-picker.sh [label]
#
# Needs: bless, hdiutil, iconutil (macOS), rsvg-convert (brew install librsvg).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LABEL=${1:-Omarchy}
OUT="$ROOT/boot/picker"
TMP=$(mktemp -d)
trap 'hdiutil detach "$TMP/mnt" >/dev/null 2>&1 || true; rm -rf "$TMP"' EXIT

# .disk_label{,_2x}: bless renders them; a scratch HFS+ image keeps it off real volumes/NVRAM
hdiutil create -size 5m -fs HFS+ -volname LBL "$TMP/lbl.dmg" >/dev/null
hdiutil attach "$TMP/lbl.dmg" -mountpoint "$TMP/mnt" >/dev/null
mkdir "$TMP/mnt/b"
bless --folder "$TMP/mnt/b" --label "$LABEL"
cp "$TMP/mnt/b/.disk_label" "$OUT/disk_label"
cp "$TMP/mnt/b/.disk_label_2x" "$OUT/disk_label_2x"
printf '%s' "$LABEL" >"$OUT/contentDetails"

# .VolumeIcon.icns from icon.svg
mkdir "$TMP/i.iconset"
for s in 16 32 128 256 512; do
	rsvg-convert -w $s -h $s "$OUT/icon.svg" -o "$TMP/i.iconset/icon_${s}x${s}.png"
	rsvg-convert -w $((s * 2)) -h $((s * 2)) "$OUT/icon.svg" -o "$TMP/i.iconset/icon_${s}x${s}@2x.png"
done
iconutil -c icns "$TMP/i.iconset" -o "$OUT/VolumeIcon.icns"
echo "boot/picker regenerated (label: $LABEL)"
