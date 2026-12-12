#!/usr/bin/env bash
# Probe one route without credentials. Prints status + Allow + body preview.
# Usage: scripts/probe-route.sh /api/example [METHOD]
set -euo pipefail
path=${1:?path}
method=${2:-OPTIONS}
tmp=$(mktemp)
code=$(curl -sS -m 20 -o "$tmp.body" -D "$tmp" -w '%{http_code}' -X "$method" "https://core.judu.lt$path" \
  -H 'Content-Type: application/json' --data '{}' 2>/dev/null || true)
echo "status: $code"
grep -iE '^(allow|content-type):' "$tmp" | tr -d '\r' || true
head -c 400 "$tmp.body" || true
echo
rm -f "$tmp" "$tmp.body"
