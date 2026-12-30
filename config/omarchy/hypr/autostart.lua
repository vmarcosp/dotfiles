-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- The portal can start before UWSM publishes the Wayland session environment.
hl.on("hyprland.start", function()
  hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user restart xdg-desktop-portal-hyprland.service xdg-desktop-portal.service")
end)

-- Assign every app a permanent workspace and launch selected apps at login.
local apps = require("hypr.login")
for _, app in ipairs(apps) do
  hl.window_rule({
    name = "app-" .. app.workspace,
    match = { initial_class = app.class },
    workspace = app.workspace .. " silent",
  })
end

o.launch_on_start("qbittorrent")
hl.on("hyprland.start", function()
  for _, app in ipairs(apps) do
    if app.autostart ~= false then
      hl.exec_cmd(o.launch(app.desktop))
    end
  end
  hl.dispatch(hl.dsp.focus({ workspace = "2" }))
end)
