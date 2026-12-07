-- Window layouts: layout definitions, screen detection and applying layouts

local M = {}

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

-- Is this the MacBook's built-in display?
local function isBuiltIn(screen)
  local name = screen:name() or ""
  return name:find("Built%-in") ~= nil or name == "Color LCD"
end

-- Function to detect which screen is which.
-- The laptop is identified by name (built-in display), not by size or by
-- being the primary screen, since scaled resolutions and "main display"
-- settings vary between monitors. "wide" is the largest external screen.
local function identifyScreens()
  local screens = hs.screen.allScreens()
  local screenMap = {}

  local function area(s) return s:frame().w * s:frame().h end

  for _, screen in ipairs(screens) do
    if isBuiltIn(screen) then
      screenMap.laptop = screen
    elseif not screenMap.wide or area(screen) > area(screenMap.wide) then
      screenMap.wide = screen
    end
  end

  -- Fallbacks: lid closed (no built-in) or laptop only (no external)
  screenMap.laptop = screenMap.laptop or screenMap.wide or hs.screen.primaryScreen()
  screenMap.wide = screenMap.wide or screenMap.laptop

  return screenMap
end

-- Function to detect which layout to use
function M.detect()
  local screens = hs.screen.allScreens()
  if #screens > 1 then
    return "work"  -- Default to work when multiple screens detected
  else
    return "laptopOnly"  -- Laptop only - no window splitting
  end
end

-- ── Window Management ─────────────────────────────────────────────────────────

-- Apply a layout
function M.apply(layoutName)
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
function M.autoApply()
  local layout = M.detect()
  hs.alert.show("Screen configuration changed - applying " .. layout .. " layout")
  hs.timer.doAfter(1, function() M.apply(layout) end)
end

return M
