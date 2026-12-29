#!/bin/bash
# Makes all pictures of the README again, in docs/pictures.
#
# 1. Parts: a small Swift program draws the real views of Lipici with invented copies.
# 2. Scenes: a headless Chrome shows them in a landscape that is drawn in code, and takes the photos.
#
# It needs Xcode, Node 22 or later and Google Chrome. To make only some pictures: pictures/make.sh hero icon
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/use-xcode.sh

mkdir -p build/parts
swift run --package-path parts Parts build/parts
node make.mjs "$@"
