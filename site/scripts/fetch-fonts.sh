#!/usr/bin/env bash
# Downloads Bonny from Fontshare into src/fonts/ (gitignored).
# Its licence (ITF FFL) allows self-hosting on our own site but not committing the file to a public repository.
set -euo pipefail
cd "$(dirname "$0")/.."

target="src/fonts/Bonny-Variable.woff2"
[[ -s "$target" ]] && exit 0

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://api.fontshare.com/v2/fonts/download/bonny" -o "$tmp/bonny.zip" \
	|| { echo "Couldn't download Bonny from Fontshare." >&2; exit 1; }
unzip -q -j "$tmp/bonny.zip" "*/Fonts/WEB/fonts/Bonny-Variable.woff2" -d "$tmp" \
	|| { echo "Bonny-Variable.woff2 is missing from the Fontshare download." >&2; exit 1; }
mkdir -p src/fonts
mv "$tmp/Bonny-Variable.woff2" "$target"
echo "Fetched $target"
