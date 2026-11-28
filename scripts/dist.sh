#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${MCEDIT_SIGN_IDENTITY:?Developer-ID-Application-Identität in MCEDIT_SIGN_IDENTITY setzen}"
: "${MCEDIT_NOTARY_PROFILE:?notarytool-Profil in MCEDIT_NOTARY_PROFILE setzen (xcrun notarytool store-credentials)}"
./scripts/bundle.sh
dmg="build/mcedit.dmg"
./scripts/make-dmg.sh "$dmg"
codesign --force --sign "$MCEDIT_SIGN_IDENTITY" --timestamp "$dmg"
xcrun notarytool submit "$dmg" --keychain-profile "$MCEDIT_NOTARY_PROFILE" --wait
xcrun stapler staple "$dmg"
echo "$dmg"
