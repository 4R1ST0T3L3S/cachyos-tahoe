-- cachyos-tahoe: macOS 26 Tahoe "Liquid Glass" look for Hyprland 0.57+ (Lua config).
-- https://github.com/4R1ST0T3L3S/cachyos-tahoe
-- Reference: /usr/share/hypr/hyprland.lua (the shipped default) and https://wiki.hypr.land

local terminal    = "alacritty"
local fileManager = "dolphin"
local browser     = "firefox"
local menu        = "fuzzel"
local mainMod     = "SUPER"

------------------
---- MONITORS ----
------------------
-- Every screen at its preferred mode, laid out automatically. Add your own
-- hl.monitor() lines here (see https://wiki.hypr.land) for refresh rate or scale.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "WhiteSur-cursors")
-- KDE/Qt apps (Dolphin, Konsole…) use Kvantum MacTahoe through the KDE platform theme.
hl.env("QT_QPA_PLATFORMTHEME", "kde")

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function ()
    -- macOS Tahoe menu bar (~/.config/quickshell).
    hl.exec_cmd("qs")
    -- Traffic lights: hyprpm loads hyprbars once, after start (never from the
    -- config body; see TRAFFIC LIGHTS). If the plugin is missing, nothing breaks.
    hl.exec_cmd("sleep 1 && hyprpm reload -n")
    hl.exec_cmd("mako")
    hl.exec_cmd("swaybg -m fill -i $HOME/.config/hypr/fondo-actual.png")
    hl.exec_cmd("hyprctl setcursor WhiteSur-cursors 24")
    hl.exec_cmd("hypridle")
    -- Wi-Fi lives in the menu bar (no nm-applet, for a clean macOS bar).
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-----------------------
---- LOOK AND FEEL ----
-----------------------
-- macOS dark: rounded windows, thin hairline border, soft deep shadow, blur.
hl.config({
    general = {
        gaps_in     = 7,
        gaps_out    = 14,
        border_size = 1,
        col = {
            -- Specular rim: light catches the top-left and bottom-right edges of the glass.
            active_border   = { colors = {"rgba(ffffff70)", "rgba(ffffff14)", "rgba(ffffff14)", "rgba(ffffff50)"}, angle = 135 },
            inactive_border = { colors = {"rgba(ffffff30)", "rgba(ffffff0a)", "rgba(ffffff24)"}, angle = 135 },
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },
    decoration = {
        rounding       = 20,
        rounding_power = 2.6,  -- squircle corners, like Apple
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled        = true,
            range          = 30,
            render_power   = 3,
            offset         = "0 8",
            color          = 0x66000000,
            color_inactive = 0x33000000,
        },
        blur = {
            enabled   = true,
            size               = 9,
            passes             = 4,
            noise              = 0.012,
            contrast           = 1.0,
            brightness         = 1.05,
            vibrancy           = 0.4,
            vibrancy_darkness  = 0.2,
            popups             = true,
            popups_ignorealpha = 0.2,
            xray               = false,
        },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
    input = {
        kb_layout    = "es",  -- install.sh sets your layout here
        follow_mouse = 1,
        sensitivity  = 0,
        touchpad = {
            natural_scroll       = false,
            disable_while_typing = true,
        },
    },
})

-- Three-finger swipe changes workspace.
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- macOS-like motion: windows zoom in from 90% with a soft spring, workspaces slide.
hl.curve("macEase",  { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.curve("linear",   { type = "bezier", points = { {0, 0}, {1, 1} } })
hl.curve("macSpring",{ type = "spring", mass = 1, stiffness = 200, damping = 22 })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4,   spring = "macSpring", style = "popin 90%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,   bezier = "macEase",   style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4,   spring = "macSpring" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3,   bezier = "macEase" })
hl.animation({ leaf = "border",      enabled = true, speed = 4,   bezier = "macEase" })
hl.animation({ leaf = "layersIn",    enabled = true, speed = 3,   bezier = "macEase",   style = "fade" })
hl.animation({ leaf = "layersOut",   enabled = true, speed = 2,   bezier = "linear",    style = "fade" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 4.5, bezier = "macEase",   style = "slide" })

-- Translucent blurred menu bar, launcher and notifications (macOS "vibrancy").
-- Quickshell menus and Control Center: real frosted glass. ignore_alpha keeps
-- their soft shadows (alpha < 0.4) out of the blur.
hl.layer_rule({ name = "blur-qs-popup", match = { namespace = "^qs-popup$" }, blur = true, ignore_alpha = 0.4 })
hl.layer_rule({ name = "blur-qs-switcher", match = { namespace = "^qs-switcher$" }, blur = true, ignore_alpha = 0.4 })
hl.layer_rule({ name = "blur-fuzzel", match = { namespace = "^launcher$" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "blur-mako",   match = { namespace = "^notifications$" }, blur = true, ignore_alpha = 0.2 })

---------------------
---- KEYBINDINGS ----
---------------------
-- Omarchy-like: Super+Enter terminal, Super+Space launcher, Super+W close.
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Space",  hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + W",      hl.dsp.window.close())
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + T",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + P",      hl.dsp.window.pseudo())
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))
hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.exit())
-- Cheat sheet of these shortcuts (Omarchy has the same idea on Super+K).
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("fuzzel --dmenu --prompt 'Atajos  ' --width 62 --lines 22 < $HOME/.config/hypr/atajos.txt"))

-- Move focus with Super + arrows.
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Workspaces 1-10 (key 0 = 10): Super+N goes there, Super+Shift+N sends the window.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Menu bar panels (Quickshell IPC).
-- App switcher, macOS ⌘Tab style (~/.config/quickshell/Switcher.qml).
-- Hold Alt, Tab / Shift+Tab to move, release Alt to go, Alt+Esc to cancel.
-- The Alt release bind is non-consuming so apps still see Alt go up.
hl.bind("ALT + Tab",         hl.dsp.exec_cmd("qs ipc call switcher next"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd("qs ipc call switcher prev"))
hl.bind("ALT + Escape",      hl.dsp.exec_cmd("qs ipc call switcher cancel"))
hl.bind("ALT + Alt_L",       hl.dsp.exec_cmd("qs ipc call switcher commit"), { release = true, non_consuming = true })
hl.bind("ALT + SHIFT + Alt_L", hl.dsp.exec_cmd("qs ipc call switcher commit"), { release = true, non_consuming = true })

hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("qs ipc call menubar toggle cc"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("qs ipc call menubar toggle clock"))

-- Scratchpad.
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces; drag/resize windows with the mouse.
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-- Screenshots: Print = area to clipboard, Shift+Print = whole screen to ~/Imágenes.
hl.bind("Print",         hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('mkdir -p "$(xdg-user-dir PICTURES)" && grim "$(xdg-user-dir PICTURES)/captura-$(date +%Y%m%d-%H%M%S).png"'))

-- Volume, brightness, keyboard backlight and media keys.
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
hl.bind("XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -d '*::kbd_backlight' set +1"),    { locked = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d '*::kbd_backlight' set 1-"),    { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

---------------------------
---- TRAFFIC LIGHTS ----
---------------------------
-- macOS title bar with the red / yellow / green buttons, drawn by the
-- hyprbars plugin (hyprwm/hyprland-plugins, built and loaded by hyprpm). Tahoe metrics, measured from the MacTahoe GTK
-- headerbars: 14 px buttons, 10 px apart, red centred 16 px from the left and
-- top edges of a 32 px bar; all three glyphs show when hovering any of them, and
-- they turn grey on inactive windows. Skipped if the plugin isn't there.
--   red    = close           yellow = minimise to special:ocultas
--   green  = full screen     double-click on the bar = maximise (zoom)
-- Minimised windows come back from the menu bar: Ventana > Ventanas minimizadas.
-- NEVER call hl.plugin.load() here: loading a plugin reloads this file, which
-- would load it again, forever, and Hyprland crashes at login. The plugin is
-- loaded once by `hyprpm reload -n` after start
-- (see AUTOSTART); this block only configures it once it is present.
if hl.plugin.hyprbars and hl.plugin.hyprbars.add_button then
    hl.config({
        plugin = {
            hyprbars = {
                bar_height                 = 32,
                bar_color                  = "rgba(2a2a2ef2)",
                bar_blur                   = true,
                ["col.text"]               = "rgba(ffffffd9)",
                bar_text_font              = "Inter",
                bar_text_size              = 10,
                bar_text_weight            = 600,
                bar_text_align             = "center",
                bar_buttons_alignment      = "left",
                bar_padding                = 8,
                bar_button_padding         = 10,
                bar_part_of_window         = true,
                bar_precedence_over_border = true,
                icon_on_hover              = true,
                inactive_button_color      = "rgba(ffffff2e)",
                on_double_click            = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
            },
        },
    })
    -- Added left to right: close, minimise, full screen.
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(ff5f57)", fg_color = "rgba(4d0000cc)", size = 14, icon = "×",
        action = [[hyprctl dispatch 'hl.dsp.window.close()']],
    })
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(febc2e)", fg_color = "rgba(995700dd)", size = 14, icon = "−",
        action = [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:ocultas", follow = false })']],
    })
    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(28c840)", fg_color = "rgba(006500dd)", size = 14, icon = "⤢",
        action = [[hyprctl dispatch 'hl.dsp.window.fullscreen()']],
    })

    -- Terminals are translucent: tint the bar the same so they read as one piece.
    hl.window_rule({
        name  = "hyprbars-terminal-tint",
        match = { class = "^(Alacritty|org.kde.konsole)$" },
        ["hyprbars:bar_color"] = "rgba(1e1e1ed1)",
    })
    -- Apps that draw their own title bar and buttons (client-side decorations).
    hl.window_rule({
        name  = "hyprbars-skip-csd",
        match = { class = "^(firefox|org.mozilla.firefox|zen|org.gnome\\..*|org.cachyos.hello)$" },
        ["hyprbars:no_bar"] = true,
    })
end

-- Apps that draw their own traffic lights (Firefox, GTK headerbars) ask the
-- compositor to minimise; Hyprland has no minimise, so treat it like our
-- yellow button: send the window to special:ocultas (restored from the menu
-- bar, Ventana > Ventanas minimizadas).
hl.on("window.minimize", function(w, minimized)
    if w and minimized ~= false then
        hl.dispatch(hl.dsp.window.move({ workspace = "special:ocultas", follow = false, window = "address:" .. w.address }))
    end
end)

-----------------------
---- WINDOW RULES ----
-----------------------
-- Firefox keeps its maximise request: its green traffic light uses it.
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = "negative:^(firefox|org.mozilla.firefox)$" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Glass terminal: Alacritty sets its own opacity; Dolphin/Konsole get a light frosting.
hl.window_rule({
    name    = "glass-kde-apps",
    match   = { class = "^(org.kde.dolphin|org.kde.konsole)$" },
    opacity = "0.92 0.85",
})

hl.window_rule({
    name  = "float-small-tools",
    match = { class = "^(org.pulseaudio.pavucontrol|nm-connection-editor|rog-control-center|nwg-look)$" },
    float = true,
})
