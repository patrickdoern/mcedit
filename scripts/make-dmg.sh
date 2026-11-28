#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")/.."
app="build/Moonlight Edit.app"
dmg="${1:-build/mcedit.dmg}"
staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT
rm -f "$dmg"
ditto "$app" "$staging/${app:t}"
ln -s /Applications "$staging/Applications"
hdiutil create -quiet -volname "Moonlight Edit" -srcfolder "$staging" -fs HFS+ -format UDZO "$dmg"
echo "$dmg"
