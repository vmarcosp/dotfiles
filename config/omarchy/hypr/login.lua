-- Shared by Hyprland and ./install.sh --inventory.
local apps = {
  { desktop = "google-chrome.desktop", class = "^google-chrome$", workspace = "1" },
  { desktop = "dev.shuv.rex-rune.desktop", class = "^dev\\.shuv\\.rex-rune$", workspace = "2" },
  { desktop = "todoist.desktop", class = "^todoist$", workspace = "3" },
}

if require("hypr.machine") == "pc" then
  apps[#apps + 1] = { desktop = "Discord.desktop", class = "^chrome-discord\\.com__", workspace = "4" }
  apps[#apps + 1] = { desktop = "hermes-desktop.desktop", class = "^com\\.nousresearch\\.hermes$", workspace = "5" }
  apps[#apps + 1] = { desktop = "spotify.desktop", class = "^Spotify$", workspace = "9" }
else
  apps[#apps + 1] = { desktop = "obsidian.desktop", class = "^md\\.obsidian\\.Obsidian$", workspace = "4" }
end

return apps
