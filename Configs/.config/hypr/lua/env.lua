-- Extra environment variables
-- dms/cursor.conf was the last effective cursor source in the legacy config.
-- NVIDIA environment variables
hl.env("NVD_BACKEND", "direct")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("GDK_SCALE", "1")
-- Cursor size
hl.env("HYPRCURSOR_THEME", "macOS")
hl.env("XCURSOR_THEME", "macOS")
hl.env("HYPRCURSOR_SIZE", "42")
hl.env("XCURSOR_SIZE", "42")
-- Allow better support for screen sharing (Google Meet, Discord, etc.)
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
-- Qt
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland")
-- Wayland as platform
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XCOMPOSEFILE", "~/.XCompose")
