-- Control your input devices.
-- See https://wiki.hypr.land/configuring/variables/#input
hl.config({
    input = {
        -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt.
        -- kb_layout = "us,dk,eu",
        kb_layout = "us",
        -- kb_options = "compose:caps", -- ,grp:shifts_toggle
        -- TODO: some day, maybe use Caps Lock as a compose key?
        kb_options = "grp:shifts_toggle",
        -- Change speed of keyboard repeat.
        repeat_rate = 40,
        repeat_delay = 600,
        -- Start with Num Lock on by default.
        numlock_by_default = true,
        touchpad = {
            -- Use natural (inverse) scrolling.
            natural_scroll = true,
            -- clickfinger_behavior = true -- Two-finger clicks for right-click.
            -- Control the speed of scrolling.
            scroll_factor = 0.4,
        },
    },
})
