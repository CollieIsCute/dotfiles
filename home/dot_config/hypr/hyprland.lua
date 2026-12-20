-- chezmoi-managed Hyprland Lua config (0.55+ Lua-ification).
-- Reference: https://wiki.hypr.land/Configuring/Start/

------------------
---- MONITORS ----
------------------

-- Default fallback - highest resolution and refresh rate available at that resolution.
hl.monitor({
  output = "",
  mode = "highres",
  position = "auto",
})

-- Left monitor — Acer XV272U 2K 170Hz
hl.monitor({
  output = "desc:Acer Technologies XV272U RV",
  mode = "2560x1440@170",
  position = "auto-left",
  scale = 1.25,
})

-- Middle monitor — ASUS ROG PG27AQDM 2K 240Hz OLED
hl.monitor({
  output = "desc:ASUSTek COMPUTER INC PG27AQDM",
  mode = "2560x1440@240",
  position = "auto",
  scale = 1.25,
  bitdepth = 10,
  cm = "hdr",
  supports_wide_color = 1,
  supports_hdr = 1,
})

-- Right monitor — MSI MP242 1080p 75Hz
hl.monitor({
  output = "desc:Microstep MSI MP242",
  mode = "1920x1080@75",
  position = "auto-center-right",
  scale = 1.0,
})

-- Dell P2314H portrait monitor - 90 degrees clockwise
hl.monitor({
  output = "desc:Dell Inc. DELL P2314H G9D5T61P768S",
  mode = "highres",
  position = "auto",
  scale = 1.25,
  transform = 1,
})

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local fileManager = "nautilus"
local noctalia = "noctalia msg"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
  -- Keep D-Bus/systemd-activated portals in the Hyprland session.
  hl.exec_cmd(
    "/usr/bin/sh -lc 'export XDG_CURRENT_DESKTOP=Hyprland; "
      .. "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && "
      .. "systemctl --user restart xdg-desktop-portal-hyprland.service && "
      .. "systemctl --user restart xdg-desktop-portal.service'"
  )
  -- Run Dropbox without its optional tray UI.
  hl.exec_cmd(
    "/usr/bin/sh -lc 'if command -v dropbox-cli >/dev/null 2>&1; then exec env -u DISPLAY -u WAYLAND_DISPLAY dropbox-cli start; fi'"
  )
  hl.exec_cmd("fcitx5 -d")
  hl.exec_cmd("noctalia")
  hl.exec_cmd("handy --start-hidden")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- Cursor themes (Hyprcursor for Wayland, XCursor as fallback)
hl.env("HYPRCURSOR_THEME", "Catppuccin Mocha Teal")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Catppuccin Mocha Green")
hl.env("XCURSOR_SIZE", "24")

-- GTK / Qt theme integration
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- fcitx5 input method
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")

---------------------
---- PERMISSIONS ----
---------------------

-- Permission changes here require a Hyprland restart, not live reload.
hl.config({
  ecosystem = {
    enforce_permissions = true,
    no_donation_nag = true,
  },
})

hl.permission({ binary = "/usr/(bin|local/bin)/noctalia", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", type = "screencopy", mode = "allow" })
hl.permission({ binary = "/usr/(bin|local/bin)/hyprpm", type = "plugin", mode = "allow" })

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
  cursor = {
    no_hardware_cursors = true,
  },
  xwayland = {
    force_zero_scaling = true,
  },
  general = {
    gaps_in = 0,
    gaps_out = 0,
  },
  decoration = {
    rounding = 5,
    active_opacity = 0.98,
    inactive_opacity = 0.92,
    shadow = {
      enabled = false,
    },
  },
  animations = {
    enabled = true,
  },
})

hl.gesture({
  fingers = 3,
  direction = "horizontal",
  action = "workspace",
})

--------------------
---- ANIMATIONS ----
--------------------

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

----------------------------------
---- DWINDLE / MASTER / MISC ----
----------------------------------

hl.config({
  dwindle = {
    preserve_split = true,
  },
  master = {
    new_status = "master",
  },
  misc = {
    disable_hyprland_logo = true,
  },
})

---------------
---- INPUT ----
---------------

hl.config({
  input = {
    -- Tauri resolves F13 by keysym; evdev otherwise names it XF86Tools.
    kb_options = "fkeys:basic_13-24",
    natural_scroll = true,
    accel_profile = "flat",
    touchpad = {
      clickfinger_behavior = true,
      natural_scroll = true,
      tap_to_click = false,
      scroll_factor = 0.7,
    },
  },
})

hl.device({
  name = "apple-inc.-magic-trackpad-usb-c",
  sensitivity = 0.6,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local secondMod = "ALT"
local thirdMod = "CTRL"

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(noctalia .. " panel-toggle launcher"))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(secondMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(secondMod .. " + L", hl.dsp.exec_cmd(noctalia .. " session lock"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(noctalia .. " panel-toggle control-center notifications"))
hl.bind(thirdMod .. " + RETURN", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + RETURN", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Arm the stop only while dictating; Shift may be released before F13.
local handyRelease
handyRelease = hl.bind("code:191", function()
  handyRelease:set_enabled(false)
  hl.exec_cmd("handy --toggle-transcription")
end, { release = true, ignore_mods = true, transparent = true })
handyRelease:set_enabled(false)
hl.bind("SHIFT + code:191", function()
  if handyRelease:is_enabled() then
    return
  end
  handyRelease:set_enabled(true)
  hl.exec_cmd("handy --toggle-transcription")
end)

hl.bind(secondMod .. " + P", hl.dsp.exec_cmd(noctalia .. " screenshot-region"))
-- Noctalia's toggle also stops replay buffers. Its start and stop commands leave them alone.
local recordRegion = [[
  if pgrep -u "$(id -u)" -f '^([^ ]*/)?(gpu-screen-recorder|com[.]dec05eba[.]gpu_screen_recorder)( |$)' >/dev/null; then
    noctalia msg plugin noctalia/screen_recorder:service all stop
  else
    noctalia msg plugin noctalia/screen_recorder:service all start region
  fi
]]
hl.bind(secondMod .. " + SHIFT + P", hl.dsp.exec_cmd(recordRegion))

-- Focus
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Workspaces 1–10 (replaces 20 explicit bind lines in the conf)
for i = 1, 10 do
  local key = i % 10
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Move window across monitors
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ monitor = "-1" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ monitor = "+1" }))

-- Swap active workspace contents while keeping each monitor's workspace ID.
local function swap_workspace_contents(direction)
  return function()
    local source_monitor, target_monitor = hl.get_active_monitor(), hl.get_monitor(direction)
    if not source_monitor or not target_monitor then
      return
    end

    local source_workspace, target_workspace = source_monitor.active_workspace, target_monitor.active_workspace
    if not source_workspace or not target_workspace or source_workspace.id <= 0 or target_workspace.id <= 0 then
      return
    end

    local source_id, target_id = source_workspace.id, target_workspace.id
    local temporary_id = 11
    while hl.get_workspace(temporary_id) do
      temporary_id = temporary_id + 1
    end

    -- Emit the final workspace-to-monitor mapping last.
    return hl.dispatch(hl.dsp.workspace.change_id({ workspace = source_workspace, id = temporary_id })).ok
      and hl.dispatch(hl.dsp.workspace.change_id({ workspace = target_workspace, id = source_id })).ok
      and hl.dispatch(hl.dsp.workspace.change_id({ workspace = source_workspace, id = target_id })).ok
      and hl.dispatch(hl.dsp.workspace.swap_monitors({ monitor1 = source_monitor, monitor2 = target_monitor }))
  end
end

for key, direction in pairs({ H = "l", J = "d", K = "u", L = "r" }) do
  hl.bind(mainMod .. " + " .. secondMod .. " + " .. key, swap_workspace_contents(direction))
end

-- Scratchpad
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Mouse drag / resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimedia / brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctalia .. " volume-up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctalia .. " volume-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(noctalia .. " volume-mute"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(noctalia .. " mic-mute"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(noctalia .. " brightness-up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctalia .. " brightness-down"), { locked = true, repeating = true })

-- Player control (locked = active on lockscreen)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(noctalia .. " media next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(noctalia .. " media toggle"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(noctalia .. " media toggle"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(noctalia .. " media previous"), { locked = true })

require("sober-99-nights")

----------------------------------
---- WINDOWS AND WORKSPACES ----
----------------------------------

-- Ignore maximize requests from apps. You'll probably like this.
hl.window_rule({
  name = "suppress-maximize",
  match = { class = ".*" },
  suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
  name = "xwayland-drag-fix",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  no_focus = true,
})

-- For Noctalia Color templates
require("noctalia").apply_theme()
