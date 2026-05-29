# SketchyBar example — real per-space app icons

Render the **real macOS Dock icons** of the apps on each yabai/aerospace space,
instead of `sketchybar-app-font` glyphs.

## Files

- **`get_icon.sh`** — `App Name` → cached PNG path. Calls `icongen` and caches
  results under `~/.cache/sketchybar/app_icons/`. No `osascript`, so no
  permission prompts.
- **`spaces_apps.sh`** — queries `yabai` and prints one line per space:
  `<space_index>\t<App A>\t<App B>...`.
- **`spaces.lua`** — a SketchyBar item (SbarLua) that creates hidden icon slots
  per space and fills them with real icons whenever windows change.

## Setup

1. Build and install `icongen` from the repo root (`make`).
2. Copy these helpers into your config, e.g.
   `~/.config/sketchybar/helpers/app_icon/`, and make them executable:
   ```sh
   chmod +x get_icon.sh spaces_apps.sh
   ```
3. Update the paths near the top of `spaces.lua` (`icon_helper`,
   `spaces_helper`) and the `icongen` path inside `get_icon.sh` to match where
   you put them.
4. `require("items.spaces")` from your SketchyBar config and `sketchybar --reload`.

## Tuning

In `spaces.lua`:

- `MAX_ICONS` — max icons shown per space (default `8`).
- `scale` (in the slot's `background.image`) — icon size on the bar (default `0.14`).
- `width` — slot width / spacing (default `22`).

## Notes

- Paths in the scripts are pinned to absolute locations (`/opt/homebrew/bin/yabai`,
  `/usr/bin/python3`) because the SketchyBar daemon runs with a minimal `PATH`.
  Adjust if your install differs.
- Updates are driven by `yabai` signals plus SketchyBar's built-in
  `front_app_switched` / `space_change` events as fallbacks.
