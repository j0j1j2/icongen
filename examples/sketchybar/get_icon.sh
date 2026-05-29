#!/usr/bin/env bash
# get_icon.sh "App Name"
# Extracts the app's icon to a cached PNG (once) and prints the PNG path.
# Uses icongen (NSWorkspace) for name->path resolution — NO osascript, so no
# Automation permission prompts. Prints nothing if it cannot resolve.

app="$1"
# Trim leading/trailing whitespace.
app="$(printf '%s' "$app" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
[ -z "$app" ] && exit 0

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
icongen="$here/bin/icongen"
cache="$HOME/.cache/sketchybar/app_icons"
mkdir -p "$cache"

# Filesystem-safe cache key (replace path separators).
safe="${app//\//_}"
png="$cache/$safe.png"

if [ -f "$png" ]; then
  echo "$png"
  exit 0
fi

"$icongen" "$app" "$png" 128 2>/dev/null
[ -f "$png" ] && echo "$png"
