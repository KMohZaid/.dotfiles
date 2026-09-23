-- Learn how to configure Hyprland: https://wiki.hypr.land/configuring/
--
-- Lua migration of the existing Hyprland configuration.
-- The legacy *.conf files are intentionally retained as a rollback reference.
-- Change your own setup in the modules below.

require("lua.variables")
require("lua.env")
require("lua.monitors")
require("lua.appearance")
require("lua.input")
require("lua.rules")
require("lua.bindings")
require("lua.autostart")

-- Add any other personal Hyprland configuration below.
-- Example: hl.window_rule({ name = "qemu-workspace", match = { class = "qemu" }, workspace = "5" })
