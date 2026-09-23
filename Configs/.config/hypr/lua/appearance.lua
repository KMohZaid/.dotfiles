-- Refer to https://wiki.hypr.land/configuring/variables/
--
-- ======== Catppuccin Mocha color variables ========
local colors = {
    mauve = "rgb(cba6f7)",
    inactive_border = "rgba(595959aa)",
}

-- https://wiki.hypr.land/configuring/variables/#general
hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            -- See the variable-types reference for information about colors.
            active_border = colors.mauve,
            inactive_border = colors.inactive_border,
        },
        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps.
        resize_on_border = false,
        -- See the Tearing documentation before enabling this.
        allow_tearing = false,
        layout = "dwindle",
    },
    -- https://wiki.hypr.land/configuring/variables/#decoration
    decoration = {
        rounding = 10,
        blur = {
            enabled = true,
            xray = false,
            special = false,
            ignore_opacity = true, -- Allows opacity blurring.
            new_optimizations = true,
            popups = true,
            input_methods = true,
            size = 8,
            passes = 2,
        },
        shadow = { enabled = true, range = 20, render_power = 3 },
    },
    -- https://wiki.hypr.land/configuring/variables/#group
    group = {
        col = {
            border_active = colors.mauve,
            border_inactive = colors.inactive_border,
            border_locked_active = colors.mauve,
            border_locked_inactive = colors.inactive_border,
        },
        groupbar = {
            font_size = 12,
            font_family = "monospace",
            font_weight_active = "ultraheavy",
            font_weight_inactive = "normal",
            indicator_height = 0,
            indicator_gap = 5,
            height = 22,
            gaps_in = 5,
            gaps_out = 0,
            text_color = "rgb(ffffff)",
            text_color_inactive = "rgba(ffffff90)",
            col = { active = "rgba(00000040)", inactive = "rgba(00000020)" },
            gradients = true,
            gradient_rounding = 0,
            gradient_round_only_edges = false,
        },
    },
    -- See https://wiki.hypr.land/configuring/dwindle-layout/
    -- TODO: pseudotile is gone in the new update; check for an alternative.
    dwindle = {
        preserve_split = true, -- You probably want this.
        force_split = 2, -- Always split on the right.
    },
    -- See https://wiki.hypr.land/configuring/master-layout/
    master = { new_status = "master" },
    -- TODO: review these settings.
    misc = {
        -- Fixes issue of things opening in workspace 1 instead of the active one.
        -- TODO: properly handle apps opened for a workspace after switching away.
        initial_workspace_tracking = false,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        focus_on_activate = true,
        anr_missed_pings = 3,
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
    },
    -- https://wiki.hypr.land/configuring/variables/#cursor
    cursor = { hide_on_key_press = true },
    xwayland = { force_zero_scaling = true },
    ecosystem = { no_update_news = true },
    animations = { enabled = true },
})

-- https://wiki.hypr.land/configuring/variables/#animations
-- Animation curves
hl.curve("specialWorkSwitch", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })

-- Animation configs
for _, animation in ipairs({
    { leaf = "layersIn", enabled = true, speed = 5, bezier = "emphasizedDecel", style = "slide" },
    { leaf = "layersOut", enabled = true, speed = 4, bezier = "emphasizedAccel", style = "slide" },
    { leaf = "fadeLayers", enabled = true, speed = 5, bezier = "standard" },
    { leaf = "windowsIn", enabled = true, speed = 5, bezier = "emphasizedDecel" },
    { leaf = "windowsOut", enabled = true, speed = 3, bezier = "emphasizedAccel" },
    { leaf = "windowsMove", enabled = true, speed = 6, bezier = "standard" },
    { leaf = "workspaces", enabled = true, speed = 5, bezier = "standard" },
    { leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "specialWorkSwitch", style = "slidefadevert 15%" },
    { leaf = "fade", enabled = true, speed = 6, bezier = "standard" },
    { leaf = "fadeDim", enabled = true, speed = 6, bezier = "standard" },
    { leaf = "border", enabled = true, speed = 6, bezier = "standard" },
}) do
    hl.animation(animation)
end
