-- ================================ --
-- x-shell keybinds — an example to copy from
-- ================================ --
-- Global shortcuts (x-shell:<name>) are handled inside the shell; the IPC
-- calls (`qs -c x-shell ipc call <target> <function>`) are for everything else
-- and for scripts. `qs -c x-shell ipc show` lists every target.
-- Needs kgrid.lua and hdr.lua loaded first (they define _G.KGrid and _G.HDR).

local dsp  = hl.dsp
local bind = hl.bind
local ipc  = function(call) return dsp.exec_cmd("qs -c x-shell ipc call " .. call) end

-- the deck (launcher) on a tap of Super, or Super+Space
bind("SUPER + Super_L", dsp.global("x-shell:launcherRelease"), { release = true })
bind("SUPER + Space",   dsp.global("x-shell:launcher"))
bind("SUPER + Tab",     dsp.global("x-shell:overview"))
bind("SUPER + G",       dsp.global("x-shell:dashboard"))
bind("SUPER + V",       dsp.global("x-shell:clipboard"))
bind("SUPER + D",       ipc("summon toggle"))
bind("SUPER + Escape",  dsp.global("x-shell:session"))
bind("CTRL + ALT + N",  dsp.global("x-shell:notifications"))
bind("CTRL + ALT + C",  ipc("notifs clear"))

-- the lock; hyprlock only while the shell is not running
local lock = "qs -c x-shell ipc call lock lock 2>/dev/null || pidof hyprlock || hyprlock"
bind("SUPER + L", dsp.exec_cmd(lock))

-- region screenshot on a frozen frame (satty), or straight to the clipboard
bind("SUPER + SHIFT + S",       ipc("screenshot region"))
bind("SUPER + SHIFT + ALT + S", ipc("screenshot regionCopy"))

-- brightness (DDC/CI on external monitors) and media, with the OSD
bind("XF86MonBrightnessUp",   ipc("brightness increment"), { locked = true })
bind("XF86MonBrightnessDown", ipc("brightness decrement"), { locked = true })
bind("XF86AudioPlay",         ipc("media playPause"),      { locked = true })
bind("XF86AudioNext",         ipc("media next"),           { locked = true })
bind("XF86AudioPrev",         ipc("media previous"),       { locked = true })

-- HDR on the focused monitor (hdr.lua)
bind("SUPER + ALT + H", function() HDR.toggle() end)

-- KGrid: move on the activity's grid, carry the window with Shift
for key, d in pairs({ left = { -1, 0 }, right = { 1, 0 }, up = { 0, -1 }, down = { 0, 1 } }) do
    bind("CTRL + SUPER + " .. key,         function() KGrid.go(d[1], d[2]) end)
    bind("CTRL + SUPER + SHIFT + " .. key, function() KGrid.go(d[1], d[2], true) end)
end

-- KGrid: switch activity (lands on its remembered cell), carry with Shift
for key, act in pairs({ Space = "main", Z = "Z", X = "X", C = "C", A = "A", S = "S", D = "D", Q = "Q", W = "W", E = "E" }) do
    bind("CTRL + SUPER + " .. key,         function() KGrid.switch_activity(act) end)
    bind("CTRL + SUPER + SHIFT + " .. key, function() KGrid.switch_activity(act, true) end)
end
