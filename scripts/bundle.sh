#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")/.."
identity="${MCEDIT_SIGN_IDENTITY:--}"
swift build -c release
bin="$(swift build -c release --show-bin-path)/MCEdit"
app="build/Moonlight Edit.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin" "$app/Contents/MacOS/MCEdit"
cp scripts/Info.plist "$app/Contents/Info.plist"
cp Sources/MCEdit/Resources/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"
cp -R Sources/MCEdit/Resources/en.lproj "$app/Contents/Resources/en.lproj"
mkdir "$app/Contents/Resources/bin"
install -m 755 scripts/mcedit "$app/Contents/Resources/bin/"
sign_flags=()
if [[ "$identity" != "-" ]]; then sign_flags=(--options runtime --timestamp); fi
codesign --force --sign "$identity" "${sign_flags[@]}" "$app"
echo "$app"
