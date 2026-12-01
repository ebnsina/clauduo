#!/usr/bin/env bash
# Builds a universal Clauduo.app and zips it to dist/Clauduo.zip.
set -euo pipefail

version="${1:-0.0.0-dev}"
cd "$(dirname "$0")/.."

swift build -c release --arch arm64 --arch x86_64
bin_dir="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"

app="dist/Clauduo.app"
rm -rf dist
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin_dir/Clauduo" "$app/Contents/MacOS/Clauduo"
sed "s/__VERSION__/$version/g" Resources/Info.plist > "$app/Contents/Info.plist"

# Ad-hoc signature: enough for Apple silicon to run it; not notarized.
codesign --force --sign - "$app"
ditto -c -k --keepParent "$app" dist/Clauduo.zip
echo "Built $app ($version) and dist/Clauduo.zip"
