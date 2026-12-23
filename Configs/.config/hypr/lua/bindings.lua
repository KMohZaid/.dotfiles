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

-- ====================== My Custom ======================
-- Switch workspaces with SUPER + [1-9].
-- Move the active window to a workspace with SUPER + SHIFT + [1-9].
for i = 1, 10 do
	local key = tostring(i % 10)
	hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }), opts("Switch to workspace " .. i))
	hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), opts("Move window to workspace " .. i))
	hl.bind(
		"SUPER + ALT + " .. key,
		hl.dsp.window.move({ workspace = i, silent = true }),
		opts("Move window to workspace " .. i .. " silently")
	)
end

-- Move/Switch to special workspace (scratchpad).
-- TODO: add more special workspaces like steam, game, music, etc.
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"), opts("Toggle scratchpad workspace"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }), opts("Move window to scratchpad"))
hl.bind("SUPER + M", hl.dsp.workspace.toggle_special("M"), opts("Toggle special workspace M"))
hl.bind(
	"SUPER + SHIFT + M",
	hl.dsp.window.move({ workspace = "special:M" }),
	opts("Move window to special workspace M")
)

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

-- Move a floating window by pixels, or a tiled one by its layout direction.
local function move_active_window(keys, description, direction, x, y)
	hl.bind(keys, function()
		local window = hl.get_active_window()
		if not window then
			return
		end
		if window.floating then
			hl.dispatch(hl.dsp.window.move({ x = x, y = y, relative = true }))
		else
			hl.dispatch(hl.dsp.window.move({ direction = direction }))
		end
	end, opts(description, { repeating = true }))
end

move_active_window("SUPER + SHIFT + CTRL + left", "Move active window left", "left", -30, 0)
move_active_window("SUPER + SHIFT + CTRL + right", "Move active window right", "right", 30, 0)
move_active_window("SUPER + SHIFT + CTRL + up", "Move active window up", "up", 0, -30)
move_active_window("SUPER + SHIFT + CTRL + down", "Move active window down", "down", 0, 30)

-- TODO: Integrate Caelestia properly.
-- TODO: set Caelestia window rules in windowrules.lua.
-- ====================== Caelestia Bindings ======================
-- Shell keybinds.
command("SUPER + Space", "Open Noctalias launcher", "noctalia msg panel-toggle launcher")
command("SUPER + Comma", "Open Noctalias settings menu", "noctalia msg settings-toggle")
command("CTRL + ALT + Delete", "Open session menu", "noctalia msg panel-toggle session")
-- Misc.
hl.bind("SUPER + SHIFT + P", hl.dsp.global("caelestia:showall"), opts("Show all windows")) -- TODO: remove this or change to DMS.
command("SUPER + L", "Lock screen", "noctalia msg session lock")
command("switch:off:Lid Switch", "Lock screen when lid closes", "noctalia msg session lock", { locked = true })
-- Switch focus to the previously focused window (Alt + Tab behavior).
hl.bind("ALT + Tab", function()
	local previous = hl.get_last_window()
	if previous then
		hl.dispatch(hl.dsp.focus({ window = previous }))
	end
end, opts("Switch focus to previously focused window"))
-- Discord/Vesktop/Equibop push-to-talk.
hl.bind("F12", hl.dsp.pass({ window = "class:^(equibop|discord|vesktop)" }), opts("Discord/Vesktop Push-To-Talk"))
-- Voice Dictation Toggle with handy.
command("SUPER + D", "Voice Dictation Toggle (handy)", "handy --toggle-transcription")
command("SUPER + SHIFT + D", "Voice Dictation Stop Switch (handy)", "handy --cancel")
-- Restore lock. TODO: why is it needed? Change to DMS one.
command("SUPER + ALT + L", "Restore Caelestia shell", V.caelestia_starter, { locked = true })
hl.bind("SUPER + ALT + L", hl.dsp.global("caelestia:lock"), opts("Lock screen (restore)", { locked = true }))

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
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), opts("Move window with mouse", { mouse = true }))
hl.bind("SUPER + Z", hl.dsp.window.drag(), opts("Move window with Z key", { mouse = true }))
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), opts("Resize window with mouse", { mouse = true }))
hl.bind("SUPER + X", hl.dsp.window.resize(), opts("Resize window with X key", { mouse = true }))
-- Resize window with keyboard.
hl.bind(
	"SUPER + SHIFT + left",
	hl.dsp.window.resize({ x = -1, y = 0, relative = true }),
	opts("Resize window left", { repeating = true })
)
hl.bind(
	"SUPER + SHIFT + right",
	hl.dsp.window.resize({ x = 1, y = 0, relative = true }),
	opts("Resize window right", { repeating = true })
)
hl.bind(
	"SUPER + SHIFT + up",
	hl.dsp.window.resize({ x = 0, y = -1, relative = true }),
	opts("Resize window up", { repeating = true })
)
hl.bind(
	"SUPER + SHIFT + down",
	hl.dsp.window.resize({ x = 0, y = 1, relative = true }),
	opts("Resize window down", { repeating = true })
)
hl.bind("CTRL + SUPER + Backslash", hl.dsp.window.center(), opts("Center window"))
hl.bind("CTRL + SUPER + ALT + Backslash", function()
	local monitor = hl.get_active_monitor()
	if not monitor then
		return
	end
	hl.dispatch(hl.dsp.window.resize({ x = math.floor(monitor.width * 0.55), y = math.floor(monitor.height * 0.70) }))
	hl.dispatch(hl.dsp.window.center())
end, opts("Resize window to 55% x 70% and center it"))
command("SUPER + ALT + Backslash", "Picture-in-picture mode", "caelestia resizer pip")
hl.bind("SUPER + P", hl.dsp.window.pin(), opts("Pin window"))
hl.bind("SUPER + F", hl.dsp.window.fullscreen(), opts("Fullscreen window"))
hl.bind("SUPER + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), opts("Fullscreen with borders"))
hl.bind("SUPER + ALT + Space", hl.dsp.window.float({ action = "toggle" }), opts("Toggle floating window"))
hl.bind("SUPER + Q", hl.dsp.window.close(), opts("Close window"))

-- Apps.
command("SUPER + Return", "Terminal", 'app2unit -- kitty --working-directory="$(omarchy-cmd-terminal-cwd)"') -- TODO: remove Omarchy.
hl.bind("SUPER + W", hl.dsp.focus({ workspace = "2" }), opts("Switch to browser workspace"))
hl.bind("SUPER + C", hl.dsp.workspace.toggle_special("Code"), opts("Open editor Workspace"))
hl.bind("SUPER + ALT + C", hl.dsp.window.move({ workspace = "special:Code" }), opts("Move window to scratchpad"))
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
command("ALT + Print", "Capture last region to clipboard", "flameshot gui --last-region --clipboard --accept-on-select && hyprctl notify 3 2000 0 'Screenshot copied to clipboard'")
command("SUPER + ALT + Print", "Capture active window to clipboard", "hyprshot -m window --clipboard-only")
command(
	"Super_L + Shift_L + Print",
	"Edit clipboard image in satty",
	"wl-paste -t image/png | GTK_THEME=Adwaita:dark satty --filename -"
)
-- Brightness.
command("XF86MonBrightnessUp", "Increase brightness", "brightnessctl set +5%", { locked = true })
command("XF86MonBrightnessDown", "Decrease brightness", "brightnessctl set 5%-", { locked = true })
-- Volume.
command("XF86AudioMicMute", "Toggle microphone mute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
command("XF86AudioMute", "Toggle audio mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
command(
	"XF86AudioRaiseVolume",
	"Increase volume",
	V.volume_unmute_cmd .. "; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ " .. V.volume_step .. "%+",
	{ locked = true, repeating = true }
)
command(
	"XF86AudioLowerVolume",
	"Decrease volume",
	V.volume_unmute_cmd .. "; wpctl set-volume @DEFAULT_AUDIO_SINK@ " .. V.volume_step .. "%-",
	{ locked = true, repeating = true }
)
-- Precise 1% multimedia adjustments with Alt modifier.
command(
	"ALT + XF86AudioRaiseVolume",
	"Volume up precise",
	V.volume_unmute_cmd .. "; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+",
	{ locked = true, repeating = true }
)
command(
	"ALT + XF86AudioLowerVolume",
	"Volume down precise",
	V.volume_unmute_cmd .. "; wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-",
	{ locked = true, repeating = true }
)
-- Clipboard, Emoji picker, Walker launcher, and menus.
command("SUPER + V", "Clipboard manager", "noctalia msg panel-toggle clipboard")
command("SUPER + Period", "Emoji/Symbols picker", "noctalia msg panel-toggle launcher /emo")
command("ALT + Space", "Open walker launcher", "walker")
command("SUPER + K", "Show key bindings", "~/.config/hypr/scripts/walker-keybinds")
hl.bind("CTRL + Space", hl.dsp.global("menu.kando.Kando:example-menu"), opts("Open Kando menu"))

-- ===================== Omarchy keybinds moved here =====================
-- ========= Tiling =========
-- TAB between workspaces. TODO: good keybinds.
hl.bind("SUPER + TAB", hl.dsp.focus({ workspace = "e+1" }), opts("Next workspace"))
hl.bind("SUPER + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }), opts("Previous workspace"))
hl.bind("SUPER + CTRL + TAB", hl.dsp.focus({ workspace = "previous" }), opts("Former workspace"))
-- TODO: try out groups.
-- Toggle groups.
hl.bind("SUPER + G", hl.dsp.group.toggle(), opts("Toggle window grouping"))
hl.bind("SUPER + ALT + G", hl.dsp.window.move({ out_of_group = true }), opts("Move active window out of group"))
-- Join groups.
for key, direction in pairs({ LEFT = "l", RIGHT = "r", UP = "u", DOWN = "d" }) do
	hl.bind(
		"SUPER + ALT + " .. key,
		hl.dsp.window.move({ into_group = direction }),
		opts("Move window to group on " .. direction)
	)
end
-- Navigate a single set of grouped windows.
hl.bind("SUPER + ALT + TAB", hl.dsp.group.next(), opts("Next window in group"))
hl.bind("SUPER + ALT + SHIFT + TAB", hl.dsp.group.prev(), opts("Previous window in group"))
-- Window navigation for grouped windows.
hl.bind("SUPER + CTRL + LEFT", hl.dsp.group.prev(), opts("Move grouped window focus left"))
hl.bind("SUPER + CTRL + RIGHT", hl.dsp.group.next(), opts("Move grouped window focus right"))
-- Scroll through a set of grouped windows with SUPER + ALT + scroll.
hl.bind("SUPER + ALT + mouse_down", hl.dsp.group.next(), opts("Next window in group"))
hl.bind("SUPER + ALT + mouse_up", hl.dsp.group.prev(), opts("Previous window in group"))
-- Activate window in a group by number.
for i = 1, 5 do
	hl.bind("SUPER + ALT + code:" .. (i + 9), hl.dsp.group.active({ index = i }), opts("Switch to group window " .. i))
end
-- XXX: Group ends.

-- ========= Utilities =========
-- Aesthetics. TODO: maybe change keybinds.
hl.bind(
	"SUPER + Backspace",
	hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }),
	opts("Toggle window transparency")
)
command("SUPER + SHIFT + Backspace", "Toggle workspace gaps", "omarchy-hyprland-workspace-toggle-gaps")
-- Toggle nightlight. TODO: useful; remove Omarchy.
command("SUPER + CTRL + N", "Toggle nightlight", "omarchy-toggle-nightlight")
