local V = require("lua.variables")

-- Browser workspace: auto-launch when workspace 2 is created empty.
-- TODO: make a script that tries a list of commands if the first one fails.
hl.on("workspace.created", function(workspace)
	if workspace.name == "2" and workspace.is_empty then
		hl.exec_cmd(V.browser)
	end
end)
hl.workspace_rule({ workspace = "2" })
-- Editor workspace rule: auto-launch editor on special workspace Code.
hl.workspace_rule({ workspace = "special:Code" }) -- , on_created_empty = "app2unit -- " .. V.editor }) -- XXX: not auto open vscode so i can use C workspace for other things too

local function rule(name, match, properties)
	properties.name = name
	properties.match = match
	hl.window_rule(properties)
end

-- TODO: test window rules properly; some regexes are old and may not match all cases.
--
-- Geeqie
rule("geeqie-float", { initial_class = "(geeqie)" }, { float = true })
rule("geeqie-center", { initial_class = "(geeqie)" }, { center = true })
rule("geeqie-size", { initial_class = "(geeqie)" }, { size = "1200 700" })
-- ============== Omarchy default window rules ==============
-- See https://wiki.hypr.land/configuring/window-rules/
rule("suppress-maximize", { class = ".*" }, { suppress_event = "maximize" }) -- TODO: maybe remove this.
-- Just a dash of opacity by default.
rule("default-opacity", { class = ".*" }, { opacity = "0.94 0.9" })
-- Remove transparency by default; opacity does not affect opaque windows.
rule("default-opaque", { class = ".*" }, { opaque = true })
-- Turn off opaque for kitty.
rule("kitty-transparent", { class = "^.*(kitty).*$" }, { opaque = false })
-- No focus stealing for kitty.
rule("kitty-no-focus-steal", { class = "^.*(kitty).*$" }, { focus_on_activate = false })

-- =============== DMS Shell window rules ==================
-- Opacity for inactive windows.
rule("inactive-opacity", { float = false, focus = false }, { opacity = "0.9 0.9" })
-- GNOME apps.
rule("gnome-rounding", { class = "^(org\\.gnome\\.)" }, { rounding = 12 })
rule("gnome-no-border", { class = "^(org\\.gnome\\..*)" }, { border_size = 0 })
-- Terminal apps: no borders.
-- TODO: borderless Zen looks good but can be confusing.
-- rule("zen-no-border", { class = "^(zen)$" }, { border_size = 0 })
-- Floating windows.
rule("calculator-float", { class = "^.*([Cc]alculator).*$" }, { float = true })
rule("blueman-float", { class = "^(blueman-manager)$" }, { float = true })
rule("nautilus-float", { class = "^(org\\.gnome\\.Nautilus)$" }, { float = true })
-- Open DMS windows as floating by default.
rule("quickshell-float", { class = "^(org.quickshell)$" }, { float = true })

-- JavaFX fix.
rule("javafx-title", { title = "^.*FX$" }, { float = true })
rule("javafx-title-prefix", { title = "^(Java)?FX.*$" }, { float = true })
rule("javafx-class-app", { class = "^.*[a-z0-9]App$" }, { float = true })
rule("javafx-class-fx", { class = "^.*FX$" }, { float = true })
-- Satty.
rule("satty", { class = "^(com\\.gabm\\.satty)$" }, { float = true, size = "1157 652", center = true })

-- Scroll nicely in the terminal. TODO: good one.
rule("terminal-scroll", { class = "(Alacritty|kitty)" }, { scroll_touchpad = 1.5 })
rule("ghostty-scroll", { class = "com.mitchellh.ghostty" }, { scroll_touchpad = 0.2 })
-- TODO: keep window rules in this file.
-- Window rules merged from nixos-dotfiles.
-- Idle inhibitors prevent swayidle/hypridle from locking during fullscreen video.
rule("fullscreen-idle-inhibit", { fullscreen = true }, { idle_inhibit = "fullscreen" })
-- Application workspace assignments.
rule("chat-workspace", { class = "^(equibop|discord|vesktop)$" }, { workspace = "3 silent" })
rule("chat-no-initial-focus", { class = "^(equibop|discord|vesktop)$" }, { no_initial_focus = true })
-- Editor workspace assignment.
rule("editor-special-workspace", { class = "^(code)$" }, { workspace = "special:Code silent" })
-- Kando pie menu.
rule("kando", { class = "menu.kando.Kando", title = "Kando Menu" }, {
	no_blur = true,
	opaque = true,
	move = { 0, 0 },
	rounding = 0,
	size = { "100%", "100%" },
	border_size = 0,
	no_anim = true,
	float = true,
	pin = true,
})

-- Enable touchpad gestures for changing workspaces.
-- See https://wiki.hypr.land/configuring/gestures/
-- hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
