#!/bin/bash
# Runs all tests. They need no permission and never touch your clipboard.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/use-xcode.sh

swift test --package-path LipiciKit "$@"
