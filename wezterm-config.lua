local wezterm = require 'wezterm'

local config = wezterm.config_builder()

config.color_scheme = 'tokyonight_night'

local act = wezterm.action

config.keys = {
  {
    key = 'v',
    mods = 'SHIFT|ALT',
    action = act.SplitVertical { domain = 'CurrentPaneDomain' },
  },
  {
    key = 'h',
    mods = 'SHIFT|ALT',
    action = act.SplitHorizontal { domain = 'CurrentPaneDomain' },
  },
  {
    key = 'q',
    mods = 'SHIFT|ALT',
    action = act.CloseCurrentPane { confirm = true },
  },
  { key = '0', mods = 'CTRL', action = act.PaneSelect },
  { key = 'n', mods = 'SHIFT|ALT', action = act.SpawnTab 'CurrentPaneDomain' },
}
config.window_background_opacity = 0.9

return config
