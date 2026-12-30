-- Shared by Hyprland and ./install.sh --inventory.
return {
  { desktop = "google-chrome.desktop", class = "^google-chrome$", workspace = "1" },
  { desktop = "dev.shuv.rex-rune.desktop", class = "^dev\\.shuv\\.rex-rune$", workspace = "2" },
  { desktop = "hermes-desktop.desktop", class = "^com\\.nousresearch\\.hermes$", workspace = "3" },
  { desktop = "Discord.desktop", class = "^chrome-discord\\.com__", workspace = "4" },
  { desktop = "todoist.desktop", class = "^todoist$", workspace = "5" },
  { desktop = "spotify.desktop", class = "^Spotify$", workspace = "6", autostart = false },
}
