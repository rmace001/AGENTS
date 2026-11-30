-- Constants
-- MODIFIERS = {"cmd"}    -- Modifiers used for app shortcuts
MODIFIERS = {"alt"}    -- Modifiers used for app shortcuts

-- App configuration
APPS = {
--   {shortcut = "`", name = "iTerm"},
  {shortcut = "1", name = "Visual Studio Code"},
  {shortcut = "2", name = "Google Chrome"},
  {shortcut = "3", name = "Ghostty"},
  {shortcut = "4", name = "Slack"},
  {shortcut = "5", name = "Microsoft Outlook"},
  {shortcut = "6", name = "Microsoft Teams"},
  {shortcut = "7", name = "Devin"},
}

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "W", function()
    hs.notify.new({title="Hammerspoon", informativeText="Hello World"}):send()
  end)

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "K", nil, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.y = f.y - 10
    win:setFrame(f)
end, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.y = f.y - 10
    win:setFrame(f)
end)

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "H", nil, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.x = f.x - 10
    win:setFrame(f)
end, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.x = f.x - 10
    win:setFrame(f)
end)

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "L", nil, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.x = f.x + 10
    win:setFrame(f)
end, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.x = f.x + 10
    win:setFrame(f)
end)

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "J", nil, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.y = f.y + 10
    win:setFrame(f)
end, function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.y = f.y + 10
    win:setFrame(f)
end)


-- tile window (left)
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "Left", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x
    f.y = max.y
    f.w = max.w / 2
    f.h = max.h
    win:setFrame(f)
end)

-- tile window (right)
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "Right", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    
    f.x = max.x + (max.w / 2)
    f.y = max.y
    f.w = max.w / 2
    f.h = max.h
    win:setFrame(f)
end)

-- center window 
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "Down", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    
    f.w = max.w * 0.72
    f.h = max.h
    f.x = max.x + (max.w - f.w) / 2
    f.y = max.y
    win:setFrame(f)
end)

-- center window (slim)
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "c", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    
    f.w = max.w * 0.5
    f.h = max.h
    f.x = max.x + (max.w - f.w) / 2
    f.y = max.y
    win:setFrame(f)
end)

-- fill window
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "Up", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    
    f.x = max.x
    f.y = max.y
    f.w = max.w
    f.h = max.h
    win:setFrame(f)
end)

-- move window to next screen

hs.hotkey.bind({"cmd", "alt", "ctrl"}, ";", function()
    local win = hs.window.focusedWindow()
    local screen = win:screen()
    -- win:setFullScreen(false)
    win:moveToScreen(screen:next())
    -- hs.timer.doAfter(0.6, function()
        -- win:setFullScreen(true)
    --   end)
end)




-- Bind application shortcuts
for _, app in ipairs(APPS) do
  hs.hotkey.bind(MODIFIERS, app.shortcut, function()
    hs.application.launchOrFocus(app.name)
  end)
end

-- Custom shortcut to open Vault folder in VS Code
-- opening vault with cmd+3 isn't actually useful
-- hs.hotkey.bind(MODIFIERS, "3", function()
--   hs.execute("/usr/local/bin/code ~/Code/Vault")
-- end)

-- mouse highlight
mouseCircle = nil
mouseCircleTimer = nil

function mouseHighlight()
    -- Delete an existing highlight if it exists
    if mouseCircle then
        mouseCircle:delete()
        if mouseCircleTimer then
            mouseCircleTimer:stop()
        end
    end
    -- Get the current co-ordinates of the mouse pointer
    mousepoint = hs.mouse.absolutePosition()
    -- Prepare a big red circle around the mouse pointer
    mouseCircle = hs.drawing.circle(hs.geometry.rect(mousepoint.x-40, mousepoint.y-40, 80, 80))
    mouseCircle:setStrokeColor({["red"]=1,["blue"]=0,["green"]=0,["alpha"]=1})
    mouseCircle:setFill(false)
    mouseCircle:setStrokeWidth(5)
    mouseCircle:show()

    -- Set a timer to delete the circle after 3 seconds
    mouseCircleTimer = hs.timer.doAfter(3, function()
      mouseCircle:delete()
      mouseCircle = nil
    end)
end
hs.hotkey.bind({"cmd","alt","shift"}, "D", mouseHighlight)

-- TEST: go to first tab w/option + 1
-- if _G.__chromeTab1 then
--   _G.__chromeTab1.hotkey:delete()
--   _G.__chromeTab1.filter:unsubscribeAll()
--   _G.__chromeTab1 = nil
-- end

-- local hotkey = hs.hotkey.new({ "cmd" }, "1", function()
--   hs.osascript.applescript([[
--     tell application "Google Chrome"
--       if (count of windows) is 0 then return
--       tell front window
--         if (count of tabs) >= 1 then
--           set active tab index to 1
--         end if
--       end tell
--     end tell
--   ]])
-- end)

-- local filter = hs.window.filter.new({ "Google Chrome" })
-- filter:subscribe(hs.window.filter.windowFocused, function()
--   hotkey:enable()
-- end)
-- filter:subscribe(hs.window.filter.windowUnfocused, function()
--   hotkey:disable()
-- end)

-- _G.__chromeTab1 = { hotkey = hotkey, filter = filter }