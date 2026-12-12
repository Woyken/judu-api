#!/usr/bin/env bash
# Rebuild the local string index from the shipped split APKs.
# Usage: scripts/extract-strings.sh <base.apk> <arm64.apk> [outdir]
set -euo pipefail
base_apk=${1:?base apk}
arm_apk=${2:?arm64 split apk}
out=${3:-/tmp/opencode/judu-analysis}
mkdir -p "$out"
unzip -o -q "$base_apk" 'assets/flutter_assets/*' -d "$out/base_x"
unzip -o -q "$arm_apk" -d "$out/arm64_x"
strings -a -n 3 "$out/arm64_x/lib/arm64-v8a/libapp.so" > "$out/libapp.strings.txt"
wc -l "$out/libapp.strings.txt"
