# Hyprland integration

x-shell expects a Hyprland **0.57+ Lua config** (`hyprland.lua`). Put these
files where your config can `require` them — copy them, or symlink them so
they follow the shell's updates:

```lua
-- in hyprland.lua; with the files in ~/.config/hypr/x-shell/
require("x-shell.kgrid")     -- the 2D workspace grid; defines _G.KGrid
require("x-shell.hdr")       -- per-monitor HDR toggle; defines _G.HDR
require("x-shell.rules")     -- layer rules for the shell's surfaces
require("x-shell.gamemode")  -- after your own settings: it overrides them while on
require("x-shell.effects")   -- window / workspace effects (hyprimate), after kgrid and gamemode
-- your keybinds after kgrid/hdr; keybinds.example.lua is a starting point
```

| File | What it does |
|---|---|
| `kgrid.lua` | KGrid: ten activities (`main`, `Z` `X` `C` `A` `S` `D` `Q` `W` `E`), each a 5×5 grid of workspaces named `activity:(x y)`. Ids are a pure function of the cell, so Hyprland's workspace slide goes the way you moved (`slide` sideways, `slidevert` up and down). Writes `$XDG_RUNTIME_DIR/hypr/<instance>/kgrid.json`, which the shell reads; edit `M.defs` / `M.W`, `M.H` to change the activities or the grid. |
| `hdr.lua` | Moves one monitor into HDR until toggled back or the config reloads; emits the custom event `hdr` so the shell re-reads the monitors. |
| `gamemode.lua` | While `$XDG_RUNTIME_DIR/hypr/<instance>/gamemode` exists (the shell's game mode toggle creates it and reloads), gaps, blur, shadows and animations are off; the shell also holds notification popups back. Load it after your own settings so it wins. |
| `rules.lua` | Hyprland's layer animations off for every `x-shell*` surface (the shell animates them itself); blur behind the translucent ones. |
| `effects.lua` + `effects/` | Window and workspace effects through the [hyprimate](https://github.com/JustinBacher/hyprimate) plugin, as shader packages in the shell's motion language: **PLOT** on open (corner brackets, the outline drawn out from them, an ink bar wiping the window in), **SEAL** on close (a block in the ground colour with a lit outline closes onto its middle line and runs in to a point), **BAND** between workspaces (a shutter crosses the screen the way KGrid moved; an activity change cuts through the ground colour). Optional — see below. |
| `keybinds.example.lua` | The shell's global shortcuts and IPC calls, the KGrid moves and activity switches. |

## Effects (optional)

Install hyprimate with hyprpm, but don't `hyprpm enable` it — `x-shell-effects`
loads it:

```sh
hyprpm add https://github.com/JustinBacher/hyprimate
```

At every session start `effects.lua` runs `x-shell-effects start`, which
loads the plugin only when hyprpm built it for the running Hyprland and the
build didn't fail — a stale `.so` can take the compositor down — then turns
the effects on. If it can't (Hyprland was updated and hyprimate isn't
rebuilt, or the build failed), Hyprland's own animations stay as they are
and a notification says so; `hyprpm update` and the next login bring the
effects back. A rebuild already running (hyprpm update at login) is waited
for. `x-shell-effects status` tells what happened this session. Until the
plugin is loaded, nothing in `effects.lua` touches the config, and game mode
switches the effects off with Hyprland's animations. The colours come from
the lab scheme (`hypr/scheme/current.lua`), so they follow paper/ink and the
accent.

During a workspace switch the shell's layers (bar, HUDs, panels) stay live
on top. The wallpaper is part of the two images hyprimate captures when the
switch starts, so the wallpaper's cell and activity labels catch up when it
ends.
