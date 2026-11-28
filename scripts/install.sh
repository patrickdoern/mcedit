#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/bundle.sh
target="/Applications/Moonlight Edit.app"
rm -rf "$target"
ditto "build/Moonlight Edit.app" "$target"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$target"
mkdir -p "$HOME/.local/bin"
install -m 755 scripts/mcedit "$HOME/.local/bin/"
echo "$target, $HOME/.local/bin/mcedit"
