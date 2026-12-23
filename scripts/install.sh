#!/usr/bin/env bash
# Installs or upgrades the Prayer Times widget for the current user.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE_ID="org.addaui.prayertimes"
TYPE="Plasma/Applet"

if kpackagetool6 --type "$TYPE" --show "$PACKAGE_ID" >/dev/null 2>&1; then
    kpackagetool6 --type "$TYPE" --upgrade "$ROOT/package"
    echo "Upgraded $PACKAGE_ID."
else
    kpackagetool6 --type "$TYPE" --install "$ROOT/package"
    echo "Installed $PACKAGE_ID."
fi

echo
echo "Add it from: Right-click panel/desktop → Add Widgets… → search \"Prayer Times\"."
echo "Existing instances pick up updates after they are reloaded (or restart Plasma: kquitapp6 plasmashell && kstart plasmashell)."
echo "Preview in a window: plasmawindowed $PACKAGE_ID"
