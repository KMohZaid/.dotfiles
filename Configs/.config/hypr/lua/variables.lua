-- TODO: remove key variables??????

-- ### Hyprland ###
-- Apps
local M = {
    -- Requires extra/papirus-icon-theme for the GTK3 icon fix.
    caelestia_starter = "QT_QPA_PLATFORMTHEME=gtk3 QT_FONT_DPI=70 caelestia shell -d",
    terminal = "kitty",
    browser = "omarchy-launch-browser",
    editor = "code",
    file_explorer = "nautilus",
    -- Misc
    volume_step = 5, -- In percent
    volume_unmute_cmd = "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0",
}

package.loaded["lua.variables"] = M
return M
