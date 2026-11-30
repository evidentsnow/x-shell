https://github.com/user-attachments/assets/f3b4dec1-1cf0-44ee-96f9-4cad47d233e7

# x-shell

A desktop shell for Hyprland, built with [Quickshell](https://quickshell.org).

## Requirements

- Hyprland 0.57+ with a Lua config (`hyprland.lua`)
- quickshell-git
- Fonts: Montserrat, JetBrains Mono, IBM Plex, Material Symbols, Noto Sans CJK
- cliphist, wl-clipboard, wtype, grim, satty, NetworkManager, BlueZ, PipeWire
- Optional: `python-materialyoucolor` and `python-pillow`, so terminals and
  GTK / Qt apps follow the shell's colours
- Optional: [hyprimate](https://github.com/JustinBacher/hyprimate) for the
  window effects — `hyprpm add` it, but don't enable it; the shell loads it

## Install

```sh
git clone https://github.com/shinkuan/x-shell ~/.config/quickshell/x-shell
cd ~/.config/quickshell/x-shell
cp config.example.json config.json
install -Dm755 bin/* -t ~/.local/bin/
ln -s "$PWD/hyprland" ~/.config/hypr/x-shell
ln -s "$PWD/systemd/x-shell.service" ~/.config/systemd/user/
systemctl --user daemon-reload
```

Then in `hyprland.lua`:

```lua
require("x-shell.kgrid")
require("x-shell.hdr")
require("x-shell.rules")
-- your own settings and keybinds here (start from x-shell/keybinds.example.lua)
require("x-shell.gamemode")
require("x-shell.effects")

hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start x-shell.service")
end)
```

## Usage

| Keys | |
|---|---|
| Super | The deck: launcher, quick settings, workspace map |
| Shift + ← → ↓ ↑ in the deck | Dashboard, Settings, Player, Overview |
| Super + Tab | Overview |
| Super + V | Clipboard |
| Super + L | Lock |
| Super + Shift + S | Screenshot |
| Ctrl + Super + arrows | Move around the workspace grid (add Shift to take the window along) |
| Ctrl + Super + Space, Z … E | Switch activity |

In the launcher, `>mode`, `>accent` and `>type` change the look, `=` is a
calculator, `;` searches the clipboard and `:` finds emoji. Everything else
is in Settings, which saves to `config.json`.

## License

MIT
