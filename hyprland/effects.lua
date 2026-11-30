-- ================================ --
-- x-shell window effects (hyprimate)
-- ================================ --
-- PLOT on open, SEAL on close — shader packages in effects/ run by the
-- hyprimate plugin. Workspace switches keep Hyprland's slide: a plugin
-- transition plays over snapshots, freezing the wallpaper while it runs.
-- Hyprland's own animations are the floor: nothing here touches them until
-- hyprimate is actually loaded, and a Hyprland update that hyprimate isn't
-- built for simply leaves them in place.
--
-- Loading is not done here but by `x-shell-effects` (started below): it only
-- loads a .so hyprpm built for the running Hyprland, then calls
-- XShellEffects.enable(), and writes the outcome to
-- $XDG_RUNTIME_DIR/hypr/<instance>/x-shell-effects. A config reload runs this
-- file again and the settings come back while the plugin is loaded; whether
-- it is, is asked from Lua, so an unloaded hyprimate never gets settings it
-- would reject. When the effects can't run, x-shell-effects notifies.
--
-- Load after gamemode.lua (game mode keeps the effects off).

local M = {}

local HOME = os.getenv("HOME") or ""
local CONFIG = os.getenv("XDG_CONFIG_HOME") or (HOME .. "/.config")
M.dir = CONFIG .. "/quickshell/x-shell/hyprland/effects"
M.duration = { open = 700, close = 560 }

local RUNTIME_DIR = os.getenv("XDG_RUNTIME_DIR")
local INSTANCE = os.getenv("HYPRLAND_INSTANCE_SIGNATURE")

-- colours from the lab scheme when there is one (bin/scheme writes it)
local function rgb(hex, fallback)
    hex = tostring(hex or fallback):gsub("^#", "")
    local r, g, b = hex:match("^(%x%x)(%x%x)(%x%x)")
    if not r then return rgb(fallback, "ebe9e4") end
    return string.format("[%.4f,%.4f,%.4f]", tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255)
end

local function colours()
    local ok, C = pcall(require, "scheme.current")
    if not ok or type(C) ~= "table" then C = {} end
    return rgb(C.border or C.onSurface, "ebe9e4"), rgb(C.primary, "b9e432"), rgb(C.background or C.surface, "0c0d0f")
end

local function params()
    local line, accent = colours()
    return string.format('{"line":%s,"accent":%s}', line, accent)
end

-- line, accent and the ground colour SEAL's block is filled with
local function ground_params()
    local line, accent, fill = colours()
    return string.format('{"line":%s,"accent":%s,"fill":%s}', line, accent, fill)
end

-- hyprimate is loaded: its one Lua function (planet_hop's curve) is
-- registered. Settings for an unloaded plugin are config errors, so this,
-- not x-shell-effects' marker, decides whether they are written.
local function loaded()
    return type(hl.plugin) == "table" and type(hl.plugin.planet_hop) == "table"
end

-- game mode turns Hyprland's animations off; these go with them
local function gaming()
    if not (RUNTIME_DIR and INSTANCE) then return false end
    local f = io.open(RUNTIME_DIR .. "/hypr/" .. INSTANCE .. "/gamemode", "r")
    if f then f:close() end
    return f ~= nil
end

function M.enable()
    if not loaded() then return end
    -- PLOT draws the window's outline where it will stay; Hyprland's popin
    -- grows the window under it from about half size. Nearly none is left —
    -- at 100% there is no native opening for hyprimate to take over, and
    -- PLOT doesn't run at all
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "emphasizedDecel", style = "popin 92%" })
    if gaming() then
        hl.config({ plugin = { hyprimate = { window = { enabled = false }, workspace = { enabled = false } } } })
        return
    end
    hl.config({
        decoration = { wobble = { enabled = false } },   -- conflicts with hyprimate
        plugin = { hyprimate = {
            window = {
                enabled = true,
                movement = { enabled = false },           -- windows stay rigid while moved
                open = {
                    enabled = true,
                    effect = M.dir .. "/plot/effect.json",
                    effect_duration = M.duration.open,
                    effect_parameters = params(),
                },
                close = {
                    enabled = true,
                    effect = M.dir .. "/seal/effect.json",
                    effect_duration = M.duration.close,
                    effect_parameters = ground_params(),
                },
            },
            workspace = { enabled = false },              -- Hyprland's own slide
        } },
    })
end

_G.XShellEffects = M

-- a config reload while the plugin stays loaded: the settings come back
M.enable()

-- not in a nested test session: that one shares the hyprpm cache and its
-- plugin is loaded by hand
if not os.getenv("DOTFILES_NESTED") then
    hl.on("hyprland.start", function()
        hl.exec_cmd("x-shell-effects start")
    end)
end

return M
