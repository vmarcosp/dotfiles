-- Keep only your personal input overrides here. Uncommented settings below
-- replace Omarchy's defaults.

-- Brazilian ABNT2 keyboard with dead keys.
-- Match the fcitx5 keyboard-br profile to preserve punctuation and accents.
local function apply_abnt2_keyboard()
  hl.config({
    input = {
      kb_layout = "br",
      kb_variant = "",
      kb_model = "",
      -- Swap right Alt and right Super; keep left modifiers unchanged.
      kb_options = "compose:caps,shift:both_capslock_cancel,altwin:swap_ralt_rwin",
    },
  })
end

apply_abnt2_keyboard()
-- Session start can re-apply systemd-localed after Lua; pin ABNT2 again then.
hl.on("hyprland.start", apply_abnt2_keyboard)

hl.config({
  misc = {
    middle_click_paste = false,
  },
  input = {
    touchpad = {
      scroll_factor = 0.3,
    },
  },
})

-- Other input overrides (repeat, mouse, touchpad) stay commented so Omarchy
-- defaults remain. Example:
-- hl.config({
--   input = {
--     repeat_rate = 40,
--     repeat_delay = 250,
--     numlock_by_default = true,
--     sensitivity = 0.35,
--     accel_profile = "flat",
--     touchpad = {
--       natural_scroll = true,
--       clickfinger_behavior = true,
--       scroll_factor = 0.4,
--       disable_while_typing = false,
--       drag_3fg = 1,
--     },
--   },
-- })

-- App-specific touchpad scroll speeds.
-- o.window("(Alacritty|kitty|foot)", { scroll_touchpad = 1.5 })

-- Enable touchpad gestures for changing workspaces.
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
-- hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Enable touchpad gestures for moving focus (helpful on scrolling layout).
-- hl.gesture({ fingers = 3, direction = "left", action = function() hl.dispatch(hl.dsp.focus({ direction = "l" })) end })
-- hl.gesture({ fingers = 3, direction = "right", action = function() hl.dispatch(hl.dsp.focus({ direction = "r" })) end })
