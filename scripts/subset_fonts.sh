#!/usr/bin/env bash
# Shrinks the bundled fonts for a smaller download (about 35% smaller
# compressed) by removing their TrueType hinting, which phones do not use.
# Every character and every OpenType layout feature (needed for Devanagari
# shaping) is kept, so text looks the same.
#
#   pip install fonttools && scripts/subset_fonts.sh path/to/original-fonts
#
# Run it on the original Google Fonts files.
set -euo pipefail
SRC=${1:?usage: scripts/subset_fonts.sh <folder with the original .ttf files>}
DST=$(dirname "$0")/../assets/fonts
for f in Mukta-Regular Mukta-SemiBold Mukta-ExtraBold YatraOne-Regular; do
  pyftsubset "$SRC/$f.ttf" --unicodes='*' --layout-features='*' \
    --glyphs='*' --notdef-outline --no-hinting --output-file="$DST/$f.ttf"
done
ls -l "$DST"/*.ttf
