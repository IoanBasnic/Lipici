#!/bin/bash
# Draws the app icon again after a change to LipiciKit/Sources/LipiciKit/Brand.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/use-xcode.sh

swift run --package-path LipiciKit MakeIcon App/Assets.xcassets/AppIcon.appiconset
