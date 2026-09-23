-- Extra autostart processes.
-- Example: hl.exec_cmd("uwsm-app -- my-service")
hl.on("hyprland.start", function()
    for _, command in ipairs({
        "nm-applet",
        "uwsm-app -- sleep 2 && env GDK_SCALE=1 equibop &",
        "uwsm-app -- voxtype --eager-processing", -- daemon: voice dictation
        "/usr/lib/polkit-kde-authentication-agent-1 || polkit-authentication-agent-1", -- polkit agent for authentication
        "sleep 3 && udiskie --appindicator -s -a -n --no-menu-checkbox-workaround", -- auto-mount with smart tray
        "noctalia", -- Noctalia Shell
        -- TODO: this appears in fullscreen and is useful; revisit its keybind ownership later.
        "uwsm-app -- swayosd-server &> /tmp/swayosd-server.log",
        "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1",
        -- Slow app launch fix: set systemd variables.
        "systemctl --user import-environment $(env | cut -d'=' -f 1)",
        "dbus-update-activation-environment --systemd --all",
        "uwsm-app -- wl-paste cliphist store",
        "walker --gapplication-service",
    }) do
        hl.exec_cmd(command)
    end
end)
