local V = require("lua.variables")

-- Application bindings.
local function opts(description, extra)
    extra = extra or {}
    extra.description = description
    return extra
end

local function command(keys, description, value, extra)
    hl.bind(keys, hl.dsp.exec_cmd(value), opts(description, extra))
end

-- Use Hyprland's dispatcher through hyprctl for dispatchers that do not yet
-- have a dedicated Lua wrapper. This keeps the existing dispatcher arguments
-- exact while the surrounding configuration is fully Lua.
local function quote(value)
    return "'" .. tostring(value):gsub("'", "'\\\"'\\\"'") .. "'"
end

local function dispatch(keys, description, name, argument, extra)
    local value = "hyprctl dispatch " .. name
    if argument and argument ~= "" then value = value .. " " .. quote(argument) end
    command(keys, description, value, extra)
end

-- ====================== My Custom ======================
-- Switch workspaces with SUPER + [1-9].
-- Move the active window to a workspace with SUPER + SHIFT + [1-9].
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }), opts("Switch to workspace " .. i))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), opts("Move window to workspace " .. i))
    hl.bind("SUPER + ALT + " .. key, hl.dsp.window.move({ workspace = i, silent = true }), opts("Move window to workspace " .. i .. " silently"))
end

-- Move/Switch to special workspace (scratchpad).
-- TODO: add more special workspaces like steam, game, music, etc.
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"), opts("Toggle scratchpad workspace"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }), opts("Move window to scratchpad"))
hl.bind("SUPER + M", hl.dsp.workspace.toggle_special("M"), opts("Toggle special workspace M"))
hl.bind("SUPER + SHIFT + M", hl.dsp.window.move({ workspace = "special:M" }), opts("Move window to special workspace M"))

-- Media control. Requires playerctl.
command("XF86AudioNext", "Next media track", "playerctl next", { locked = true })
command("XF86AudioPause", "Pause media", "playerctl play-pause", { locked = true })
command("XF86AudioPlay", "Play media", "playerctl play-pause", { locked = true })
command("XF86AudioPrev", "Previous media track", "playerctl previous", { locked = true })
command("SUPER + Escape", "Toggle media play/pause", "playerctl play-pause")
command("Alt_R + Right", "Next media track (laptop)", "playerctl next")
command("Alt_R + Left", "Previous media track (laptop)", "playerctl previous")
command("Alt_R + Escape", "Toggle media play/pause (laptop)", "playerctl play-pause")
-- ====================== Additional Custom Bindings ======================
-- Additional application shortcuts (merged from nixos-dotfiles).
command("CTRL + SHIFT + Escape", "Open btop system monitor", "btop")

-- Move active window around workspace with SUPER + SHIFT + CTRL + arrows.
local move_active = "grep -q \"true\" <<< $(hyprctl activewindow -j | jq -r .floating) && hyprctl dispatch moveactive"
command("SUPER + SHIFT + CTRL + left", "Move activewindow to the left", move_active .. " -30 0 || hyprctl dispatch movewindow l", { repeating = true })
command("SUPER + SHIFT + CTRL + right", "Move activewindow to the right", move_active .. " 30 0 || hyprctl dispatch movewindow r", { repeating = true })
command("SUPER + SHIFT + CTRL + up", "Move activewindow up", move_active .. " 0 -30 || hyprctl dispatch movewindow u", { repeating = true })
command("SUPER + SHIFT + CTRL + down", "Move activewindow down", move_active .. " 0 30 || hyprctl dispatch movewindow d", { repeating = true })

-- TODO: Integrate Caelestia properly.
-- TODO: set Caelestia window rules in windowrules.lua.
-- ====================== Caelestia Bindings ======================
-- Shell keybinds.
command("SUPER + Space", "Open Noctalias launcher", "noctalia msg panel-toggle launcher")
command("SUPER + Comma", "Open Noctalias settings menu", "noctalia msg settings-toggle")
command("CTRL + ALT + Delete", "Open session menu", "noctalia msg panel-toggle session")
-- Misc.
dispatch("SUPER + SHIFT + P", "Show all windows", "global", "caelestia:showall") -- TODO: remove this or change to DMS.
command("SUPER + L", "Lock screen", "noctalia msg session lock")
command("switch:off:Lid Switch", "Lock screen when lid closes", "noctalia msg session lock", { locked = true })
-- Switch focus to the previously focused window (Alt + Tab behavior).
dispatch("ALT + Tab", "Switch focus to previously focused window", "focuscurrentorlast")
-- Discord/Vesktop/Equibop push-to-talk.
dispatch("F12", "Discord/Vesktop Push-To-Talk", "pass", "class:^(equibop|discord|vesktop)")
-- Voice Dictation Toggle with voxtype.
command("SUPER + D", "Voice Dictation Toggle (voxtype)", "voxtype record toggle --clipboard")
-- Restore lock. TODO: why is it needed? Change to DMS one.
command("SUPER + ALT + L", "Restore Caelestia shell", V.caelestia_starter, { locked = true })
dispatch("SUPER + ALT + L", "Lock screen (restore)", "global", "caelestia:lock", { locked = true })

-- Media.
-- TODO: make variables for all DMS commands so they can be changed later.
-- TODO: organize and add descriptions.
command("CTRL + SUPER + Space", "Toggle media playback", "noctalia msg media toggle", { locked = true })
command("CTRL + SUPER + Equal", "Next media track", "noctalia msg media next", { locked = true })
command("CTRL + SUPER + Minus", "Previous media track", "noctalia msg media previous", { locked = true })
command("XF86AudioPlay", "Toggle media playback", "noctalia msg media toggle", { locked = true })
command("XF86AudioPause", "Toggle media playback", "noctalia msg media toggle", { locked = true })
command("XF86AudioNext", "Next media track", "noctalia msg media next", { locked = true })
command("XF86AudioPrev", "Previous media track", "noctalia msg media previous", { locked = true })
command("XF86AudioStop", "Stop media playback", "noctalia msg media stop", { locked = true })
-- Restart DMS shell.
command("CTRL + SUPER + ALT + R", "Restart DMS shell", "dms restart", { release = true })

-- Window actions.
hl.bind("SUPER + left", hl.dsp.focus({ direction = "left" }), opts("Move focus left"))
hl.bind("SUPER + right", hl.dsp.focus({ direction = "right" }), opts("Move focus right"))
hl.bind("SUPER + up", hl.dsp.focus({ direction = "up" }), opts("Move focus up"))
hl.bind("SUPER + down", hl.dsp.focus({ direction = "down" }), opts("Move focus down"))
-- Move/resize window with mouse.
dispatch("SUPER + mouse:272", "Move window with mouse", "movewindow", nil, { mouse = true })
dispatch("SUPER + Z", "Move window with Z key", "movewindow", nil, { mouse = true })
dispatch("SUPER + mouse:273", "Resize window with mouse", "resizewindow", nil, { mouse = true })
dispatch("SUPER + X", "Resize window with X key", "resizewindow", nil, { mouse = true })
-- Resize window with keyboard.
dispatch("SUPER + SHIFT + left", "Resize window left", "resizeactive", "-1% 0", { repeating = true })
dispatch("SUPER + SHIFT + right", "Resize window right", "resizeactive", "1% 0", { repeating = true })
dispatch("SUPER + SHIFT + up", "Resize window up", "resizeactive", "0 -1%", { repeating = true })
dispatch("SUPER + SHIFT + down", "Resize window down", "resizeactive", "0 1%", { repeating = true })
dispatch("CTRL + SUPER + Backslash", "Center window", "centerwindow", "1")
dispatch("CTRL + SUPER + ALT + Backslash", "Resize window to 55% x 70%", "resizeactive", "exact 55% 70%")
dispatch("CTRL + SUPER + ALT + Backslash", "Center resized window", "centerwindow", "1")
command("SUPER + ALT + Backslash", "Picture-in-picture mode", "caelestia resizer pip")
dispatch("SUPER + P", "Pin window", "pin")
hl.bind("SUPER + F", hl.dsp.window.fullscreen(), opts("Fullscreen window"))
hl.bind("SUPER + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), opts("Fullscreen with borders"))
dispatch("SUPER + ALT + Space", "Toggle floating window", "togglefloating")
hl.bind("SUPER + Q", hl.dsp.window.close(), opts("Close window"))

-- Apps.
command("SUPER + Return", "Terminal", "app2unit -- kitty --working-directory=\"$(omarchy-cmd-terminal-cwd)\"") -- TODO: remove Omarchy.
hl.bind("SUPER + W", hl.dsp.focus({ workspace = "2" }), opts("Switch to browser workspace"))
hl.bind("SUPER + C", hl.dsp.workspace.toggle_special("Code"), opts("Open editor Workspace"))
command("SUPER + E", "Open file explorer", "app2unit -- " .. V.file_explorer)
command("CTRL + ALT + Escape", "Open btop in terminal", "kitty btop")
command("CTRL + ALT + V", "Open audio control panel", "app2unit -- pavucontrol")

-- Screenshots and screen recording.
-- TODO: organize and add descriptions; maybe change to good keybinds.
-- Disabled alternatives while trying another process:
-- command("Print", "Capture output to clipboard", "hyprshot -m output --clipboard-only", { locked = true })
-- command("SUPER + Print", "Capture frozen region", "hyprshot -m region --freeze --clipboard-only")
command("Print", "Capture full screen to clipboard", "flameshot full --clipboard", { locked = true })
command("SUPER + Print", "Capture region", "flameshot gui")
command("SUPER + SHIFT + C", "Color picker", "hyprpicker -a")
command("ALT + Print", "Capture active window to clipboard", "hyprshot -m window --clipboard-only")
command("Super_L + Shift_L + Print", "Edit clipboard image in satty", "wl-paste -t image/png | GTK_THEME=Adwaita:dark satty --filename -")
-- Brightness.
command("XF86MonBrightnessUp", "Increase brightness", "brightnessctl set +5%", { locked = true })
command("XF86MonBrightnessDown", "Decrease brightness", "brightnessctl set 5%-", { locked = true })
-- Volume.
command("XF86AudioMicMute", "Toggle microphone mute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
command("XF86AudioMute", "Toggle audio mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
command("XF86AudioRaiseVolume", "Increase volume", V.volume_unmute_cmd .. "; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ " .. V.volume_step .. "%+", { locked = true, repeating = true })
command("XF86AudioLowerVolume", "Decrease volume", V.volume_unmute_cmd .. "; wpctl set-volume @DEFAULT_AUDIO_SINK@ " .. V.volume_step .. "%-", { locked = true, repeating = true })
-- Precise 1% multimedia adjustments with Alt modifier.
command("ALT + XF86AudioRaiseVolume", "Volume up precise", V.volume_unmute_cmd .. "; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+", { locked = true, repeating = true })
command("ALT + XF86AudioLowerVolume", "Volume down precise", V.volume_unmute_cmd .. "; wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-", { locked = true, repeating = true })
-- Clipboard, Emoji picker, Walker launcher, and menus.
command("SUPER + V", "Clipboard manager", "noctalia msg panel-toggle clipboard")
command("SUPER + Period", "Emoji/Symbols picker", "noctalia msg panel-toggle launcher /emo")
command("ALT + Space", "Open walker launcher", "walker")
command("SUPER + K", "Show key bindings", "~/.config/hypr/scripts/walker-keybinds")

-- ===================== Omarchy keybinds moved here =====================
-- ========= Tiling =========
-- TAB between workspaces. TODO: good keybinds.
dispatch("SUPER + TAB", "Next workspace", "workspace", "e+1")
dispatch("SUPER + SHIFT + TAB", "Previous workspace", "workspace", "e-1")
dispatch("SUPER + CTRL + TAB", "Former workspace", "workspace", "previous")
-- TODO: try out groups.
-- Toggle groups.
dispatch("SUPER + G", "Toggle window grouping", "togglegroup")
dispatch("SUPER + ALT + G", "Move active window out of group", "moveoutofgroup")
-- Join groups.
for key, direction in pairs({ LEFT = "l", RIGHT = "r", UP = "u", DOWN = "d" }) do
    dispatch("SUPER + ALT + " .. key, "Move window to group on " .. direction, "moveintogroup", direction)
end
-- Navigate a single set of grouped windows.
dispatch("SUPER + ALT + TAB", "Next window in group", "changegroupactive", "f")
dispatch("SUPER + ALT + SHIFT + TAB", "Previous window in group", "changegroupactive", "b")
-- Window navigation for grouped windows.
dispatch("SUPER + CTRL + LEFT", "Move grouped window focus left", "changegroupactive", "b")
dispatch("SUPER + CTRL + RIGHT", "Move grouped window focus right", "changegroupactive", "f")
-- Scroll through a set of grouped windows with SUPER + ALT + scroll.
dispatch("SUPER + ALT + mouse_down", "Next window in group", "changegroupactive", "f")
dispatch("SUPER + ALT + mouse_up", "Previous window in group", "changegroupactive", "b")
-- Activate window in a group by number.
for i = 1, 5 do dispatch("SUPER + ALT + code:" .. (i + 9), "Switch to group window " .. i, "changegroupactive", i) end
-- XXX: Group ends.

-- ========= Utilities =========
-- Aesthetics. TODO: maybe change keybinds.
command("SUPER + Backspace", "Toggle window transparency", "hyprctl dispatch setprop \"address:$(hyprctl activewindow -j | jq -r '.address')\" opaque toggle")
command("SUPER + SHIFT + Backspace", "Toggle workspace gaps", "omarchy-hyprland-workspace-toggle-gaps")
-- Toggle nightlight. TODO: useful; remove Omarchy.
command("SUPER + CTRL + N", "Toggle nightlight", "omarchy-toggle-nightlight")
