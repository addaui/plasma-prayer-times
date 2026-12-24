#!/usr/bin/env bash
# Builds a .plasmoid archive from the package directory.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$ROOT/dist"
VERSION="$(sed -n 's/.*"Version": "\(.*\)".*/\1/p' "$ROOT/package/metadata.json")"
OUT="$ROOT/dist/org.addaui.prayertimes-$VERSION.plasmoid"
rm -f "$ROOT/dist/org.addaui.prayertimes-"*.plasmoid
(cd "$ROOT/package" && zip -qr "$OUT" . -x '*.DS_Store' '*__pycache__*')
echo "Wrote $OUT"
