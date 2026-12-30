-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Steam and CS2 share workspace 6.
o.window("^steam$", { workspace = "6" })

-- CS2 on the desktop: real fullscreen so tearing/scanout engage. Borderless
-- only maximizes under the bar, and Hyprland then copies every frame.
o.window("^(cs2|steam_app_730)$", {
  workspace = "6",
  tag = "-default-opacity",
  opacity = "1 1 override",
  opaque = true,
  no_blur = true,
  no_anim = true,
  no_shadow = true,
  rounding = 0,
  border_size = 0,
  content = "game",
  immediate = true,
  fullscreen = true,
  sync_fullscreen = true,
  idle_inhibit = "always",
})
