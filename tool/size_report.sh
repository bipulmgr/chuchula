#!/usr/bin/env bash
# Prints what a Play Store user actually downloads for an app bundle.
#
#   tool/size_report.sh build/app/outputs/bundle/release/app-release.aab
#
# Play serves each phone only the pieces it needs (one CPU type, one screen
# density, its languages), so the .aab file size and the universal APK size
# are much bigger than the real download. bundletool's get-size reports the
# compressed download size per CPU type (ABI), which is the number to watch.
# Needs Java. Downloads bundletool once into build/.
set -euo pipefail

AAB=${1:-build/app/outputs/bundle/release/app-release.aab}
BT_VERSION=1.18.1
BT_JAR=build/bundletool-$BT_VERSION.jar
OUT=build/size-report
mkdir -p "$OUT"

if [ ! -f "$BT_JAR" ]; then
  curl -fsSL -o "$BT_JAR" \
    "https://github.com/google/bundletool/releases/download/$BT_VERSION/bundletool-all-$BT_VERSION.jar"
fi

rm -f "$OUT/app.apks"
java -jar "$BT_JAR" build-apks --bundle="$AAB" --output="$OUT/app.apks" >/dev/null

echo "== Download size in bytes, per CPU type (what Play shows as the download)"
java -jar "$BT_JAR" get-size total --apks="$OUT/app.apks" --dimensions=ABI

echo
echo "== Biggest files in the bundle (uncompressed bytes)"
unzip -l "$AAB" | awk 'NR>3 && $4 != "" {print $1, $4}' | sort -rn | head -25

echo
echo "== Bundle size by top-level area (uncompressed bytes)"
unzip -l "$AAB" | awk 'NR>3 && $4 != "" {split($4,p,"/"); k=p[1]"/"p[2]; if (p[2] ~ /^lib$|^assets$/) k=k"/"p[3]; s[k]+=$1} END {for (k in s) print s[k], k}' | sort -rn | head -15
