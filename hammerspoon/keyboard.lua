-- Keyboard shortcuts

local layouts = require("layouts")

-- Modifier keys: cmd, alt, ctrl, shift
local hyper = {"cmd", "alt", "ctrl"}

-- ── Layouts ───────────────────────────────────────────────────────────────────

hs.hotkey.bind(hyper, "W", function() layouts.apply("work") end)
hs.hotkey.bind(hyper, "H", function() layouts.apply("homeOffice") end)
hs.hotkey.bind(hyper, "L", function() layouts.apply("laptopOnly") end)
hs.hotkey.bind(hyper, "A", function() layouts.apply(layouts.detect()) end) -- Auto-detect


-- ── Debug ─────────────────────────────────────────────────────────────────────

-- Show focused window's app name
hs.hotkey.bind(hyper, "D", function()
  local win = hs.window.focusedWindow()
  if win then
    local app = win:application()
    hs.alert.show("App: " .. app:name() .. "\nTitle: " .. win:title())
  end
end)

-- ── Other ─────────────────────────────────────────────────────────────────────

-- All other keyboard shortcuts are defined in Vorssaint
