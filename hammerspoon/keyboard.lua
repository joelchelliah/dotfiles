-- Keyboard shortcuts

local layouts = require("layouts")

-- Modifier keys: cmd, alt, ctrl, shift
local hyper = {"cmd", "alt", "ctrl"}

-- ── Layouts ───────────────────────────────────────────────────────────────────

hs.hotkey.bind(hyper, "W", function() layouts.apply("work") end)
hs.hotkey.bind(hyper, "H", function() layouts.apply("homeOffice") end)
hs.hotkey.bind(hyper, "L", function() layouts.apply("laptopOnly") end)
hs.hotkey.bind(hyper, "A", function() layouts.apply(layouts.detect()) end) -- Auto-detect

-- ── Window Movement ───────────────────────────────────────────────────────────

hs.hotkey.bind(hyper, "Left", function()
  local win = hs.window.focusedWindow()
  if win then win:move({0, 0, 0.5, 1}, nil, true, 0) end
end)

hs.hotkey.bind(hyper, "Right", function()
  local win = hs.window.focusedWindow()
  if win then win:move({0.5, 0, 0.5, 1}, nil, true, 0) end
end)

hs.hotkey.bind(hyper, "Up", function()
  local win = hs.window.focusedWindow()
  if win then win:move({0, 0, 1, 0.5}, nil, true, 0) end
end)

hs.hotkey.bind(hyper, "Down", function()
  local win = hs.window.focusedWindow()
  if win then win:move({0, 0.5, 1, 0.5}, nil, true, 0) end
end)

hs.hotkey.bind(hyper, "F", function()
  local win = hs.window.focusedWindow()
  if win then win:maximize(0) end
end)

-- ── Screens ───────────────────────────────────────────────────────────────────

-- Move window to next/previous screen
hs.hotkey.bind(hyper, "N", function()
  local win = hs.window.focusedWindow()
  if win then win:moveToScreen(win:screen():next(), true, true, 0) end
end)

hs.hotkey.bind(hyper, "P", function()
  local win = hs.window.focusedWindow()
  if win then win:moveToScreen(win:screen():previous(), true, true, 0) end
end)

-- ── Debug ─────────────────────────────────────────────────────────────────────

-- Show focused window's app name
hs.hotkey.bind(hyper, "D", function()
  local win = hs.window.focusedWindow()
  if win then
    local app = win:application()
    hs.alert.show("App: " .. app:name() .. "\nTitle: " .. win:title())
  end
end)
