#!/bin/bash
# Runs all tests, and checks that no text is missing in the file with the translations.
# The tests need no permission and never touch your clipboard.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/use-xcode.sh

swift test --package-path LipiciKit "$@"
scripts/check-texts.sh
