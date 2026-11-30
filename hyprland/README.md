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
-- your keybinds after kgrid/hdr; keybinds.example.lua is a starting point
```

| File | What it does |
|---|---|
| `kgrid.lua` | KGrid: ten activities (`main`, `Z` `X` `C` `A` `S` `D` `Q` `W` `E`), each a 5×5 grid of workspaces named `activity:(x y)`. Ids are a pure function of the cell, so Hyprland's workspace slide goes the way you moved (`slide` sideways, `slidevert` up and down). Writes `$XDG_RUNTIME_DIR/hypr/<instance>/kgrid.json`, which the shell reads; edit `M.defs` / `M.W`, `M.H` to change the activities or the grid. |
| `hdr.lua` | Moves one monitor into HDR until toggled back or the config reloads; emits the custom event `hdr` so the shell re-reads the monitors. |
| `gamemode.lua` | While `$XDG_RUNTIME_DIR/hypr/<instance>/gamemode` exists (the shell's game mode toggle creates it and reloads), gaps, blur, shadows and animations are off; the shell also holds notification popups back. Load it after your own settings so it wins. |
| `rules.lua` | Hyprland's layer animations off for every `x-shell*` surface (the shell animates them itself); blur behind the translucent ones. |
| `keybinds.example.lua` | The shell's global shortcuts and IPC calls, the KGrid moves and activity switches. |
