-- ================================ --
-- x-shell window and workspace effects (hyprimate)
-- ================================ --
-- PLOT on open, SEAL on close, BAND between workspaces — shader packages in
-- effects/ run by the hyprimate plugin. Hyprland's own animations are the
-- floor: nothing here touches them until hyprimate is actually loaded, and a
-- Hyprland update that hyprimate isn't built for simply leaves them in place.
--
-- Loading is not done here but by `x-shell-effects` (started below): it only
-- loads a .so hyprpm built for the running Hyprland, then calls
-- XShellEffects.enable(), and writes the outcome to
-- $XDG_RUNTIME_DIR/hypr/<instance>/x-shell-effects. A config reload runs this
-- file again and the settings come back while the plugin is loaded; whether
-- it is, is asked from Lua, so an unloaded hyprimate never gets settings it
-- would reject. When the effects can't run, x-shell-effects notifies.
--
-- Load after kgrid.lua (BAND learns the move's axis from it) and after
-- gamemode.lua (game mode keeps the effects off).

local M = {}

local HOME = os.getenv("HOME") or ""
local CONFIG = os.getenv("XDG_CONFIG_HOME") or (HOME .. "/.config")
M.dir = CONFIG .. "/quickshell/x-shell/hyprland/effects"
M.duration = { open = 700, close = 560, workspace = 640 }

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

local function params(extra)
    local line, accent = colours()
    return string.format('{"line":%s,"accent":%s%s}', line, accent, extra or "")
end

-- line, accent and the ground colour (SEAL's block, BAND's shutter)
local function ground_params(extra)
    local line, accent, fill = colours()
    return string.format('{"line":%s,"accent":%s,"fill":%s%s}', line, accent, fill, extra or "")
end

-- hyprimate is loaded: its one Lua function (planet_hop's curve) is
-- registered. Settings for an unloaded plugin are config errors, so this,
-- not x-shell-effects' marker, decides whether they are written.
local function loaded()
    return type(hl.plugin) == "table" and type(hl.plugin.planet_hop) == "table"
end

-- KGrid picks an axis before every switch; BAND gets it as a parameter.
-- hl.config() only schedules the refresh hyprimate reads it in, and a
-- switch latches the parameters it starts with, so a changed axis has to
-- land before the switch: returning true tells KGrid to switch a tick later.
-- Moves along the same axis as the last one go straight through.
local AXIS = { slide = 0, slidevert = 1, fade = 2 }
local axis_now = 0
local function on_axis(style)
    local axis = AXIS[style] or 0
    if axis == axis_now then return false end
    axis_now = axis
    hl.config({ plugin = { hyprimate = { workspace = {
        effect_parameters = ground_params(string.format(',"axis":%d', axis)),
    } } } })
    return true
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
    -- hyprimate runs the workspace progress through a named curve before the
    -- shader sees it; BAND eases once itself, so this one is a straight line
    hl.curve("xshellLinear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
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
            workspace = {
                enabled = true,
                style = "rotation",                       -- supplies the curve, the overlays and the fallback
                options = { rotation = {
                    curve = "xshellLinear",               -- BAND eases its own progress
                    keep_overlays_static = true,          -- the shell's layers stay live on top: the KGrid HUD shows during the switch
                } },
                effect = M.dir .. "/band/effect.json",
                effect_duration = M.duration.workspace,
                effect_parameters = ground_params(',"axis":0'),  -- axis_now
            },
        } },
    })
    axis_now = 0
    if _G.KGrid then _G.KGrid.axis_hook = on_axis end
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
