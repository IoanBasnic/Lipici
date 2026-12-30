#!/bin/bash
# Compares the texts in the code with the file that has their translations (LANG-7).
# The compiler lists all texts while it builds, so this needs a build: scripts/test.sh runs both.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/use-xcode.sh

catalog="LipiciKit/Sources/LipiciKit/Languages/Localizable.xcstrings"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

folder="$(find LipiciKit/.build -name Language.stringsdata -path "*/LipiciKit-t.build/*" -exec dirname {} \; | head -1)"
[ -n "$folder" ] || { echo "There is no build yet. Run scripts/test.sh first."; exit 1; }

# A list from a file that was deleted can still be there, so only existing files count.
lists=()
while IFS= read -r file; do
  lists+=("$folder/$(basename "$file" .swift).stringsdata")
done < <(find LipiciKit/Sources/LipiciKit -name "*.swift")

echo '{"sourceLanguage" : "en", "strings" : {}, "version" : "1.0"}' > "$work/Localizable.xcstrings"
xcrun xcstringstool sync "$work/Localizable.xcstrings" --stringsdata "${lists[@]}"
xcrun xcstringstool print "$work/Localizable.xcstrings" | sort > "$work/code"
xcrun xcstringstool print "$catalog" | sort > "$work/catalog"

[ -s "$work/code" ] || { echo "The compiler has found no texts."; exit 1; }
if ! diff "$work/code" "$work/catalog" > "$work/difference"; then
  echo "The code and Localizable.xcstrings do not fit together:"
  sed -n -e 's/^< /  only in the code:    /p' -e 's/^> /  only in the catalog: /p' "$work/difference"
  exit 1
fi
echo "All $(wc -l < "$work/code" | tr -d ' ') lines of text are in the catalog."
