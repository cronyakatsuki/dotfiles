------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
  output            = "DP-2",
  mode              = "2560x1440@180",
  position          = "auto",
  scale             = "auto",
  vrr               = true,
  bitdepth          = 10,
  cm                = "hdr",
  sdr_eotf          = "gamma22",
  sdrbrightness     = 1.0,
  sdrsaturation     = 1.1,
  sdr_max_luminance = 200,
  max_avg_luminance = 400,
  max_luminance     = 400,
  sdr_min_luminance = 0,
})


hl.config({
  render = {
    direct_scanout = 2,
    cm_auto_hdr = 0,
    non_shader_cm = 2,
  }
})

---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local app         = "uwsm app --"
local terminal    = "ghostty"
local fileManager = terminal .. " -e yazi"
local menu        = "vicinae toggle"
local browser     = "zen.desktop"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
  hl.exec_cmd("uwsm app -- quickshell")
  hl.exec_cmd("systemctl --user start stasis.service")
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
  hl.exec_cmd(app .. " wbg /home/crony/pic/Wallpapers/luffy.png")
  hl.exec_cmd("systemctl --user start vicinae.service")
  hl.exec_cmd("clipse --listen")
end)

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
  general = {
    gaps_in       = 5,
    gaps_out      = 10,
    border_size   = 2,
    col           = {
      active_border   = "rgb(f5e0dc)",
      inactive_border = "rgb(313244)",
    },
    allow_tearing = true,
    layout        = "master",
  },

  animations = {
    enabled = true,
  },
})

-- Decorations
hl.config({
  decoration = {
    blur = {
      enabled = true,
      size = 15,
      passes = 3,
      ignore_opacity = true,
      noise = 0.5,
      contrast = 2,
      brightness = 0.5,

      new_optimizations = true,
      xray = false,
    },
    rounding = 25,
    rounding_power = 2,

    dim_inactive = true,
    dim_strength = 0.2,

    shadow = {
      enabled = true,
      range = 28,
      render_power = 3,
      color = "rgb(11111b)"
    }
  }
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

-- Default springs
hl.curve("easy", { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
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
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
  master = {
    mfact = 0.50,
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
  scrolling = {
    fullscreen_on_one_column = true,
  },
})

----------------
----  MISC  ----
----------------

hl.config({
  misc = {
    force_default_wallpaper    = 0,    -- Set to 0 or 1 to disable the anime mascot wallpapers
    disable_hyprland_logo      = true, -- If true disables the random hyprland logo / anime girl background. :(
    mouse_move_enables_dpms    = true,
    key_press_enables_dpms     = true,
    focus_on_activate          = true,
    allow_session_lock_restore = true,
    vrr                        = 2,
  },
  cursor = {
    min_refresh_rate = 60,
  },
  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
})


---------------
---- INPUT ----
---------------

hl.config({
  input = {
    kb_layout     = "hr",
    kb_variant    = "us",
    follow_mouse  = 0,
    sensitivity   = 0, -- -1.0 - 1.0, 0 means no modification.
    accel_profile = "flat",
    touchpad      = {
      natural_scroll = false,
    },
  },
})

---------------------
---- KEYBINDINGS ----
---------------------

hl.config({
  binds = {
    allow_workspace_cycles = true,
    movefocus_cycles_fullscreen = true,
  }
})

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(app .. " " .. terminal))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(app .. " " .. browser))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.exec_cmd(app .. " hyprlock"))
local closeWindowBind = hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + CTRL + E", hl.dsp.exec_cmd(app .. " wlogout"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(app .. " " .. fileManager))
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
-- hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(app .. " " .. menu)) -- Vicinae doesn't need a specific binding with hyprland

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + j", hl.dsp.layout("cyclenext"))
hl.bind(mainMod .. " + k", hl.dsp.layout("cycleprev"))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.layout("swapnext"))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.layout("swapprev"))

-- Fullscreen focused window
hl.bind(mainMod .. " + f", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Screenshots (grim + slurp via ~/.config/hypr/scripts/screenshot.sh)
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh region"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh region-clipboard"))
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh full"))

-- Notification daemon panel
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("qs ipc call notifications toggle"))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 9 do
  local key = i % 9 -- 10 maps to key 0
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Focus previous workspace
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous" }))

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+"),
  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),
  { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
  { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Clipboard scratchpad (clipse)
local clipSpawnPending = false

hl.bind(mainMod .. " + V", function()
  if clipSpawnPending then return end
  if #hl.get_windows({ title = "clipse" }) > 0 then
    hl.dispatch(hl.dsp.workspace.toggle_special("clip"))
  else
    clipSpawnPending = true
    hl.exec_cmd("ghostty --title=clipse -e clipse -enable-real-time")
  end
end)

hl.on("window.open", function(win)
  if clipSpawnPending and win and win.title == "clipse" then
    clipSpawnPending = false
    local activeSpecial = hl.get_active_special_workspace()
    if not activeSpecial or activeSpecial.name ~= "special:clip" then
      hl.dispatch(hl.dsp.workspace.toggle_special("clip"))
    end
  end
end)

-- Bluetooth scratchpad (bluetuith)
local btSpawnPending = false

hl.bind(mainMod .. " + SHIFT + B", function()
  if btSpawnPending then return end
  if #hl.get_windows({ title = "bluetuith" }) > 0 then
    hl.dispatch(hl.dsp.workspace.toggle_special("bt"))
  else
    btSpawnPending = true
    hl.exec_cmd("ghostty --title=bluetuith -e bluetuith")
  end
end)

hl.on("window.open", function(win)
  if btSpawnPending and win and win.title == "bluetuith" then
    btSpawnPending = false
    local activeSpecial = hl.get_active_special_workspace()
    if not activeSpecial or activeSpecial.name ~= "special:bt" then
      hl.dispatch(hl.dsp.workspace.toggle_special("bt"))
    end
  end
end)

-- Audio mixer scratchpad (wiremix)
local mixerSpawnPending = false

hl.bind(mainMod .. " + SHIFT + M", function()
  if mixerSpawnPending then return end
  if #hl.get_windows({ title = "wiremix" }) > 0 then
    hl.dispatch(hl.dsp.workspace.toggle_special("mix"))
  else
    mixerSpawnPending = true
    hl.exec_cmd("ghostty --title=wiremix -e wiremix")
  end
end)

hl.on("window.open", function(win)
  if mixerSpawnPending and win and win.title == "wiremix" then
    mixerSpawnPending = false
    local activeSpecial = hl.get_active_special_workspace()
    if not activeSpecial or activeSpecial.name ~= "special:mix" then
      hl.dispatch(hl.dsp.workspace.toggle_special("mix"))
    end
  end
end)

-- NetworkManager scratchpad (nmtui)
local netSpawnPending = false

hl.bind(mainMod .. " + SHIFT + N", function()
  if netSpawnPending then return end
  if #hl.get_windows({ title = "nmtui" }) > 0 then
    hl.dispatch(hl.dsp.workspace.toggle_special("net"))
  else
    netSpawnPending = true
    hl.exec_cmd("ghostty --title=nmtui -e nmtui")
  end
end)

hl.on("window.open", function(win)
  if netSpawnPending and win and win.title == "nmtui" then
    netSpawnPending = false
    local activeSpecial = hl.get_active_special_workspace()
    if not activeSpecial or activeSpecial.name ~= "special:net" then
      hl.dispatch(hl.dsp.workspace.toggle_special("net"))
    end
  end
end)
--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

local _suppressMaximizeRule = hl.window_rule({
  -- Ignore maximize requests from all apps. You'll probably like this.
  name           = "suppress-maximize-events",
  match          = { class = ".*" },

  suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
  -- Fix some dragging issues with XWayland
  name     = "fix-xwayland-drags",
  match    = {
    class      = "^$",
    title      = "^$",
    xwayland   = true,
    float      = true,
    fullscreen = false,
    pin        = false,
  },

  no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
  name  = "move-hyprland-run",
  match = { class = "hyprland-run" },

  move  = "20 monitor_h-120",
  float = true,
})

hl.workspace_rule({ workspace = "1", layout = "monocle" })
hl.workspace_rule({ workspace = "4", layout = "monocle" })
hl.workspace_rule({ workspace = "5", layout = "monocle" })

hl.window_rule({
  match = { workspace = 6 },
  float = true,
  center = false,
})

-- Setting up window rules for specific programs to open on specific workspaces
hl.window_rule({
  match = { class = "zen" },
  workspace = "1",
})

hl.window_rule({
  match = { class = "eu.betterbird.Betterbird" },
  workspace = "1",
})

hl.window_rule({
  match = { class = "vesktop" },
  workspace = "4",
})

hl.window_rule({
  match = { class = "hayase" },
  workspace = "5",
})

hl.window_rule({
  match = { class = "heroic" },
  workspace = "6",
})

hl.window_rule({
  match = { class = "steam" }, -- Steam client itself: NOT game content
  workspace = "6",
})

hl.window_rule({
  match = { class = "^(osu!)$" },
  workspace = "6",
  immediate = true,
  no_vrr = true,
  content = "game", -- content-type game → direct scanout eligible
})

-- nested gamescope windows: declare game content so they are eligible for
-- direct scanout (needs render:non_shader_cm=2 for correct HDR metadata
-- passthrough; note: DS does not fix nested gamescope's 8-bit PQ buffers)
hl.window_rule({
  match = { class = "^(gamescope)$" },
  content = "game",
})

-- Steam/proton game windows report class steam_app_<appid>: declare game
-- content so they are eligible for direct scanout too
hl.window_rule({
  match = { class = "^(steam_app_[0-9]+)$" },
  content = "game",
})

-- Direct scanout for SDR games (osu!): Hyprland can't color-manage an SDR
-- surface onto an HDR output without a shader (DS_BLOCK_CM), so flip the
-- monitor to SDR while osu! runs and restore HDR when it's gone. DS also
-- requires: real fullscreen + content=game + no open special workspaces or
-- notifications on the monitor (nested gamescope can never qualify: its
-- subsurfaces are structurally ineligible). See 2026-12-06 DS investigation.
-- NOTE: DP-2 is hardcoded to match the monitor block above.
local DS_SDR_CLASSES = { ["osu!"] = true }
local function dsSetMonitorCm(cm)
  hl.monitor({
    output            = "DP-2",
    mode              = "2560x1440@180",
    position          = "auto",
    scale             = "auto",
    vrr               = true,
    bitdepth          = 10,
    cm                = cm,
    sdr_eotf          = "gamma22",
    sdrbrightness     = 1.0,
    sdrsaturation     = 1.1,
    sdr_max_luminance = 200,
    max_avg_luminance = 400,
    max_luminance     = 400,
    sdr_min_luminance = 0,
  })
end
local function dsIsSdrGame(w)
  local ok, cls = pcall(function() return w and w.class end)
  return ok and cls ~= nil and DS_SDR_CLASSES[cls] or false
end
hl.on("window.open", function(w)
  if dsIsSdrGame(w) then dsSetMonitorCm("auto") end
end)
hl.on("window.class", function(w)
  if dsIsSdrGame(w) then dsSetMonitorCm("auto") end
end)
hl.on("window.fullscreen", function(w)
  if dsIsSdrGame(w) then dsSetMonitorCm("auto") end
end)
hl.on("window.close", function(w)
  if dsIsSdrGame(w) then dsSetMonitorCm("hdr") end
end)

hl.window_rule({
  name              = "clipse-scratchpad",
  match             = { title = "clipse" },
  float             = true,
  focus_on_activate = true,
  size              = "60% 90%",

  workspace         = "special:clip",
})

hl.window_rule({
  name              = "bluetuith-scratchpad",
  match             = { title = "bluetuith" },
  float             = true,
  focus_on_activate = true,
  size              = "60% 90%",

  workspace         = "special:bt",
})

hl.window_rule({
  name              = "wiremix-scratchpad",
  match             = { title = "wiremix" },
  float             = true,
  focus_on_activate = true,
  size              = "60% 90%",

  workspace         = "special:mix",
})

hl.window_rule({
  name              = "nmtui-scratchpad",
  match             = { title = "nmtui" },
  float             = true,
  focus_on_activate = true,
  size              = "60% 90%",

  workspace         = "special:net",
})

-- Setup layer rule for vicinae
hl.layer_rule({
  match = { namespace = "vicinae" },
  name = "vicinae-blur",
  blur = true,
  ignore_alpha = 0
})
