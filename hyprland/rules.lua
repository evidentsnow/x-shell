-- ================================ --
-- x-shell layer rules
-- ================================ --
-- The shell animates its own surfaces (the deck's camera, the clipboard
-- panel's wipe, the lock's doors), so Hyprland's layer animations stay off
-- for every x-shell namespace. The panels built on the older Theme blur what
-- is behind them when `appearance.opacity` is below 1.

hl.layer_rule({
    name    = "x-shell-no-anim",
    match   = { namespace = "^x-shell(-.*)?$" },
    no_anim = true,
})

hl.layer_rule({
    name         = "x-shell-blur",
    match        = { namespace = "^(x-shell|x-shell-summon)$" },
    blur         = true,
    ignore_alpha = 0.5,
})
