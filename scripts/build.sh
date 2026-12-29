#!/bin/bash
# Builds the app. Usage: scripts/build.sh [Debug|Release]
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/use-xcode.sh

configuration="${1:-Debug}"
xcodebuild -project Lipici.xcodeproj -scheme Lipici -configuration "$configuration" \
  -derivedDataPath build/DerivedData -quiet build
echo "build/DerivedData/Build/Products/$configuration/Lipici.app"
