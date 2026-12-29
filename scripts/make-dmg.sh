#!/bin/bash
# Builds the app and makes build/Lipici.dmg. See specs/5-sharing.md.
#
# Without any settings the app is signed for this Mac only, and macOS warns
# other people when they open it. To sign it for everybody, set:
#
#   SIGN_IDENTITY   name of a "Developer ID Application" certificate in your keychain
#   NOTARY_PROFILE  name of a profile made with: xcrun notarytool store-credentials
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/use-xcode.sh

app="build/DerivedData/Build/Products/Release/Lipici.app"
image="build/Lipici.dmg"

# Not in this folder: macOS adds hidden attributes to files on the Desktop and
# in iCloud Drive, and a signature does not allow them.
content="$(mktemp -d)"
trap 'rm -rf "$content"' EXIT

echo "Building the app..."
rm -rf "$app"
xcodebuild -project Lipici.xcodeproj -scheme Lipici -configuration Release \
  -destination "generic/platform=macOS" -derivedDataPath build/DerivedData -quiet \
  DEPLOYMENT_POSTPROCESSING=YES STRIP_INSTALLED_PRODUCT=YES build 2>&1 |
  grep -v "IDESchemeActionsInvocationRecord" || true
[ -d "$app" ] || { echo "The build failed."; exit 1; }

# Debug information would tell everybody where this folder is (SHARE-6).
if grep -rqa "$HOME" "$app"; then echo "The app contains a path from this Mac."; exit 1; fi

echo "Making the disk image..."
rm -f "$image"
ditto --norsrc --noextattr "$app" "$content/Lipici.app"
ln -s /Applications "$content/Applications"

if [ -n "${SIGN_IDENTITY:-}" ]; then
  codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$content/Lipici.app"
fi
codesign --verify --strict "$content/Lipici.app"

hdiutil create -quiet -volname Lipici -srcfolder "$content" -format UDZO "$image"

if [ -n "${SIGN_IDENTITY:-}" ]; then
  codesign --timestamp --sign "$SIGN_IDENTITY" "$image"
fi

if [ -n "${SIGN_IDENTITY:-}" ] && [ -n "${NOTARY_PROFILE:-}" ]; then
  echo "Waiting for Apple to check the app..."
  xcrun notarytool submit "$image" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$image"
  echo "Done: $image opens on other Macs without a warning."
else
  echo "Done: $image"
  echo "It is not checked by Apple. macOS warns people when they open it."
fi
