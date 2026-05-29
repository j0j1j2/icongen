# icongen

A tiny macOS CLI that extracts an application's **real icon** to a PNG of an
**exact pixel size** — with **no permission prompts**.

```sh
icongen "Safari" safari.png 64
icongen /Applications/Visual\ Studio\ Code.app vscode.png 128
```

Real per-space app icons in SketchyBar, powered by `icongen`
([example](examples/sketchybar)):

![SketchyBar showing real per-space app icons](docs/sketchybar-demo.png)

## Why

Extracting a macOS app icon from the command line is surprisingly awkward:

| Approach | Problem |
| --- | --- |
| `sips` on the `.icns` | Modern apps ship icons inside `Assets.car` (asset catalogs); `sips` can't read them. |
| AppleScript / `osascript` to resolve the app path | Triggers macOS **Automation (TCC) permission prompts** every time. |
| Reading the master image | You get the 1024×1024 master, then have to downscale it yourself. |

`icongen` uses `NSWorkspace` — the same path Finder and the Dock use — so it:

- ✅ Reads `.icns` **and** `Assets.car` icons correctly
- ✅ Resolves an app **by name** (matching running apps) — **no AppleScript, no TCC prompt**
- ✅ Renders into a fixed-size bitmap, so the output is **exactly** `<size>×<size>` px

## Usage

```
icongen <app-name-or-bundle-path> <output.png> [size]
```

- `<app-name-or-bundle-path>` — either an app display name (e.g. `"Google Chrome"`,
  resolved against currently running apps) or a full `.app` bundle path.
- `<output.png>` — where to write the PNG.
- `[size]` — output edge length in pixels (default `128`).

Exit codes: `0` success, `2` app could not be resolved, `1` other failure.

## Build

Requires the Xcode command-line tools (`swiftc`).

```sh
make            # builds ./bin/icongen
make install    # installs to $(PREFIX)/bin (default /usr/local)
```

## Example: real Dock icons in SketchyBar

The [`examples/sketchybar`](examples/sketchybar) folder shows how to render the
**real app icons** of the windows on each yabai/aerospace space in your
[SketchyBar](https://github.com/FelixKratz/SketchyBar), instead of the usual
`sketchybar-app-font` glyphs.

- `get_icon.sh` — app name → cached PNG path (calls `icongen`, caches under
  `~/.cache/sketchybar/app_icons`)
- `spaces_apps.sh` — queries yabai for the `space → apps` mapping
- `spaces.lua` — SketchyBar item that fills per-space icon slots on window changes

See the comments in those files for wiring details.

## License

MIT
