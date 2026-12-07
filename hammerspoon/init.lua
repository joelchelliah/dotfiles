-- Hammerspoon Configuration
-- Window management and screen layouts
--
--   layouts.lua   layout definitions, screen detection, applying layouts
--   keyboard.lua  keyboard shortcuts

-- ~/.hammerspoon/init.lua is a symlink into the dotfiles repo. Resolve it so
-- require() finds the sibling modules there instead of in ~/.hammerspoon.
local configDir = hs.fs.pathToAbsolute(hs.configdir .. "/init.lua"):match("(.*)/")
package.path = configDir .. "/?.lua;" .. package.path

-- Disable animation for faster window movements
hs.window.animationDuration = 0

local layouts = require("layouts")
require("keyboard")

-- ── Screen Watcher ────────────────────────────────────────────────────────────

-- Uncomment to auto-apply layout when screens change
-- local screenWatcher = hs.screen.watcher.new(layouts.autoApply)
-- screenWatcher:start()

-- ── Initialization ────────────────────────────────────────────────────────────

hs.alert.show("Hammerspoon config loaded")

-- Auto-reload config when any .lua file in the dotfiles folder changes
ConfigWatcher = hs.pathwatcher.new(configDir, function(files)
  for _, file in pairs(files) do
    if file:sub(-4) == ".lua" then
      hs.reload()
      return
    end
  end
end):start()
