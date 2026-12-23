#!/usr/bin/env bash
# Installs Thmanyah Sans for the current user from font files the user has
# already obtained from the official site (https://font.thmanyah.com/).
# This script does not download or redistribute the font.
#
# Usage: ./scripts/install-thmanyah-font.sh [directory-with-font-files]
# Default directory: ~/Downloads
set -euo pipefail

SRC="${1:-$HOME/Downloads}"
DEST="$HOME/.local/share/fonts/thmanyah"

if [ ! -d "$SRC" ]; then
    echo "Font directory not found: $SRC" >&2
    echo "Usage: $0 [directory-with-thmanyah-sans-font-files]" >&2
    exit 1
fi

mapfile -d '' FILES < <(
    find "$SRC" -maxdepth 4 -type f \( \
        -iname 'thmanyah*sans*.ttf' -o \
        -iname 'thmanyah*sans*.otf' -o \
        -iname 'thmanyah*sans*.woff2' \
    \) -print0
)

if [ "${#FILES[@]}" -eq 0 ]; then
    cat >&2 <<EOF
No Thmanyah Sans font files were found in: $SRC

Thmanyah is not bundled with this widget. Request the official download at
https://font.thmanyah.com/ (the site emails the font files), extract them, then
rerun this script with the folder containing the extracted files:

    $0 /path/to/extracted/fonts
EOF
    exit 1
fi

mkdir -p "$DEST"
for file in "${FILES[@]}"; do
    cp -f "$file" "$DEST/"
    echo "Installed $(basename "$file")"
done

fc-cache -f "$DEST" >/dev/null 2>&1 || fc-cache -f >/dev/null 2>&1
echo
echo "Thmanyah Sans is now available to your user account (not to the widget package)."
echo "Reopen the widget's settings. Arabic text will use it automatically."
