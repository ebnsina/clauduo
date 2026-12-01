#!/usr/bin/env bash
# Installs or updates Clauduo from the latest GitHub release.
#   curl -fsSL https://raw.githubusercontent.com/ebnsina/clauduo/main/install.sh | bash
set -euo pipefail

url="https://github.com/ebnsina/clauduo/releases/latest/download/Clauduo.zip"

[[ "$(uname -s)" == "Darwin" ]] || { echo "Clauduo runs on macOS only." >&2; exit 1; }
major="$(sw_vers -productVersion | cut -d. -f1)"
(( major >= 14 )) || { echo "Clauduo needs macOS 14 (Sonoma) or later; this Mac has $(sw_vers -productVersion)." >&2; exit 1; }

dest="/Applications"
[[ -w "$dest" ]] || dest="$HOME/Applications"
mkdir -p "$dest"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading Clauduo…"
curl -fsSL "$url" -o "$tmp/Clauduo.zip" || { echo "Download failed: $url" >&2; exit 1; }
ditto -x -k "$tmp/Clauduo.zip" "$tmp"

pkill -x Clauduo 2>/dev/null || true
rm -rf "$dest/Clauduo.app"
mv "$tmp/Clauduo.app" "$dest/"
# The app isn't notarized; clear the download flag so macOS opens it without a warning.
xattr -dr com.apple.quarantine "$dest/Clauduo.app" 2>/dev/null || true

open "$dest/Clauduo.app"
echo "Installed $dest/Clauduo.app. Look for it in your menu bar."
