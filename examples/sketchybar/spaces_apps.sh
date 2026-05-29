#!/usr/bin/env bash
# Prints one line per mission-control space that has windows:
#   <space_index>\t<App A>\t<App B>...
# Apps are unique and sorted. Used by spaces.lua to render real app icons.

yabai -m query --windows 2>/dev/null | python3 -c '
import sys, json, collections
try:
    wins = json.load(sys.stdin)
except Exception:
    sys.exit(0)
by_space = collections.defaultdict(set)
for w in wins:
    sp = w.get("space")
    app = w.get("app")
    # Skip minimized/hidden-less? keep all visible windows.
    if sp and app:
        by_space[sp].add(app)
for sp in sorted(by_space):
    print(str(sp) + "\t" + "\t".join(sorted(by_space[sp])))
'
