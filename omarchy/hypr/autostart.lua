-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- The portal can start before UWSM publishes the Wayland session environment.
hl.on("hyprland.start", function()
  hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user restart xdg-desktop-portal-hyprland.service xdg-desktop-portal.service")
end)

-- Login layout. Rules stay disabled outside the login window so windows
-- opened later land on the current workspace.
local function restore_login_layout(startup_apps, focused_workspace)
  local rules = {}
  for _, app in ipairs(startup_apps) do
    local rule = hl.window_rule({
      name = "startup-" .. app.workspace,
      match = { initial_class = app.class },
      workspace = app.workspace .. " silent",
    })
    rule:set_enabled(false)
    table.insert(rules, rule)
  end

  hl.on("hyprland.start", function()
    for _, rule in ipairs(rules) do
      rule:set_enabled(true)
    end

    for _, app in ipairs(startup_apps) do
      hl.exec_cmd(o.launch(app.desktop))
    end

    if focused_workspace then
      hl.exec_cmd("hyprctl dispatch workspace " .. focused_workspace)
    end

    hl.timer(function()
      for _, rule in ipairs(rules) do
        rule:set_enabled(false)
      end
    end, { timeout = 30000, type = "oneshot" })
  end)
end

if require("hypr.machine") == "pc" then
  o.launch_on_start("qbittorrent")

  -- Snapshot of the open panels on 2026-11-20. Workspace 2 stays focused.
  restore_login_layout({
    { desktop = "google-chrome.desktop", class = "^google-chrome$", workspace = "1" },
    { desktop = "com.mitchellh.ghostty.desktop", class = "^com\\.mitchellh\\.ghostty$", workspace = "2" },
    { desktop = "todoist.desktop", class = "^todoist$", workspace = "3" },
    { desktop = "Discord.desktop", class = "^chrome-discord\\.com__", workspace = "4" },
    { desktop = "hermes-desktop.desktop", class = "^com\\.nousresearch\\.hermes$", workspace = "5" },
    { desktop = "spotify.desktop", class = "^Spotify$", workspace = "9" },
  }, "2")
end

if require("hypr.machine") == "macbook" then
  restore_login_layout({
    { desktop = "google-chrome.desktop", class = "^google-chrome$", workspace = "1" },
    { desktop = "dev.shuv.rex-rune.desktop", class = "^dev\\.shuv\\.rex-rune$", workspace = "2" },
    { desktop = "todoist.desktop", class = "^todoist$", workspace = "3" },
    { desktop = "obsidian.desktop", class = "^md\\.obsidian\\.Obsidian$", workspace = "4" },
  })
end
