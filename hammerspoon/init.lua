-- Hammerspoon Configuration
-- Window management and screen layouts

-- Disable animation for faster window movements
hs.window.animationDuration = 0

-- ── Layout Definitions ────────────────────────────────────────────────────────

-- Define your app layouts for different screen setups
-- Format: {app_name, unit_rect, screen_name}
-- unit_rect: {x, y, width, height} where values are 0-1 (percentage of screen)

local layouts = {
  -- Work setup: Laptop + Widescreen monitor
  work = {
    {"IntelliJ IDEA",      {0.00, 0, 0.40, 1}, "wide"}, -- Left 40% (behind VS Code)
    {"Code",               {0.00, 0, 0.40, 1}, "wide"}, -- Left 40% (front)
    {"Google Chrome",      {0.40, 0, 0.30, 1}, "wide"}, -- Middle 30%
    {"Slack",              {0.70, 0, 0.30, 1}, "wide"}, -- Right 30%
    {"Ghostty",            {0, 0, 1, 1},       "laptop"}, -- Full laptop screen
  },

  -- Home office setup: Laptop + Large monitor
  homeOffice = {
    {"IntelliJ IDEA",      {0.00, 0, 0.50, 1}, "wide"}, -- Left 50% (behind VS Code)
    {"Code",               {0.00, 0, 0.50, 1}, "wide"}, -- Left 50% (front)
    {"Slack",              {0.50, 0, 0.50, 1}, "wide"}, -- Right 50% (behind Chrome)
    {"Google Chrome",      {0.50, 0, 0.50, 1}, "wide"}, -- Right 50% (front)
    {"Ghostty",            {0, 0, 1, 1},       "laptop"}, -- Full laptop screen
  },

  -- Laptop only: Full screen for focused app
  laptopOnly = {
    {"Ghostty",            {0, 0, 1, 1}, "laptop"}, -- Full screen
  }
}

-- ── Screen Detection ──────────────────────────────────────────────────────────

-- Function to detect which screen is which
-- You can customize this based on your actual screen resolutions
local function identifyScreens()
  local screens = hs.screen.allScreens()
  local screenMap = {}

  for _, screen in ipairs(screens) do
    local frame = screen:frame()
    local name = screen:name()

    -- Identify screens by their characteristics
    -- Adjust these thresholds based on your actual screens
    if frame.w > 2500 then  -- Typical ultrawide monitor width
      screenMap.wide = screen
    else  -- Laptop screen or smaller monitor
      if screen == hs.screen.primaryScreen() or #screens == 1 then
        screenMap.laptop = screen
      end
    end
  end

  -- If only one screen, use it for everything
  if #screens == 1 then
    screenMap.wide = screens[1]
    screenMap.laptop = screens[1]
  end

  -- Fallback: if we couldn't identify screens, use primary for everything
  if not screenMap.laptop then screenMap.laptop = hs.screen.primaryScreen() end
  if not screenMap.wide then screenMap.wide = hs.screen.primaryScreen() end

  return screenMap
end

-- Function to detect which layout to use
local function detectLayout()
  local screens = hs.screen.allScreens()
  if #screens > 1 then
    return "work"  -- Default to work when multiple screens detected
  else
    return "laptopOnly"  -- Laptop only - no window splitting
  end
end

-- ── Window Management ─────────────────────────────────────────────────────────

-- Apply a layout
local function applyLayout(layoutName)
  local layout = layouts[layoutName]
  if not layout then
    hs.alert.show("Layout '" .. layoutName .. "' not found")
    return
  end

  local screenMap = identifyScreens()
  local applied = 0
  local notFound = {}

  for _, appLayout in ipairs(layout) do
    local appName = appLayout[1]
    local unitRect = appLayout[2]
    local screenName = appLayout[3]

    local app = hs.application.find(appName)
    if app then
      local targetScreen = screenMap[screenName]
      if targetScreen then
        -- Get all windows for the app, not just main window
        local windows = app:allWindows()
        for _, win in ipairs(windows) do
          -- Only move standard windows (skip popups, dialogs, etc)
          if win:isStandard() then
            -- Calculate exact frame based on screen size
            local screenFrame = targetScreen:fullFrame()  -- Use fullFrame to include menu bar area
            local x = screenFrame.x + (screenFrame.w * unitRect[1])
            local y = screenFrame.y + (screenFrame.h * unitRect[2])
            local w = screenFrame.w * unitRect[3]
            local h = screenFrame.h * unitRect[4]

            win:setFrame({x = x, y = y, w = w, h = h}, 0)
            applied = applied + 1
          end
        end
      end
    else
      table.insert(notFound, appName)
    end
  end

  local msg = "Applied " .. layoutName .. " (" .. applied .. " windows)"
  if #notFound > 0 then
    msg = msg .. "\nNot found: " .. table.concat(notFound, ", ")
  end
  hs.alert.show(msg)
end

-- Auto-apply layout when screens change
local function autoApplyLayout()
  local layout = detectLayout()
  hs.alert.show("Screen configuration changed - applying " .. layout .. " layout")
  hs.timer.doAfter(1, function() applyLayout(layout) end)
end

-- ── Keyboard Shortcuts ────────────────────────────────────────────────────────

-- Modifier keys: cmd, alt, ctrl, shift
local hyper = {"cmd", "alt", "ctrl"}

-- Apply layouts manually
hs.hotkey.bind(hyper, "W", function() applyLayout("work") end)
hs.hotkey.bind(hyper, "H", function() applyLayout("homeOffice") end)
hs.hotkey.bind(hyper, "L", function() applyLayout("laptopOnly") end)
hs.hotkey.bind(hyper, "A", function() applyLayout(detectLayout()) end) -- Auto-detect

-- Basic window movements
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

-- Move window to next/previous screen
hs.hotkey.bind(hyper, "N", function()
  local win = hs.window.focusedWindow()
  if win then win:moveToScreen(win:screen():next(), true, true, 0) end
end)

hs.hotkey.bind(hyper, "P", function()
  local win = hs.window.focusedWindow()
  if win then win:moveToScreen(win:screen():previous(), true, true, 0) end
end)

-- Debug: Show focused window's app name
hs.hotkey.bind(hyper, "D", function()
  local win = hs.window.focusedWindow()
  if win then
    local app = win:application()
    hs.alert.show("App: " .. app:name() .. "\nTitle: " .. win:title())
  end
end)

-- ── Screen Watcher ────────────────────────────────────────────────────────────

-- Uncomment to auto-apply layout when screens change
-- local screenWatcher = hs.screen.watcher.new(autoApplyLayout)
-- screenWatcher:start()

-- ── Initialization ────────────────────────────────────────────────────────────

hs.alert.show("Hammerspoon config loaded")

-- Auto-reload config when this file changes
hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", function(files)
  local doReload = false
  for _, file in pairs(files) do
    if file:sub(-4) == ".lua" then
      doReload = true
    end
  end
  if doReload then
    hs.reload()
  end
end):start()
