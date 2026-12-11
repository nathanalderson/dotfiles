-- Toggle system light/dark mode with keyboard.
-- fn+shift+F1 (shift+brightness_down) on macbook keyboard
-- ctrl+shift+F1 on microsoft keyboard
local appearanceToggle = {}
local systemKeyTap
local consumingBrightnessDecrement = false

local function toggleAppearance()
    local success, result = hs.osascript.applescript([[
tell application "System Events" to tell appearance preferences to set dark mode to not dark mode
]])
    if not success then
        hs.alert.show("Could not toggle appearance: " .. tostring(result))
    end
end

local function handleSystemKey(event)
    local systemKey = event:systemKey()
    if systemKey.key ~= "BRIGHTNESS_DOWN" then
        return false
    end

    if not systemKey.down then
        if consumingBrightnessDecrement then
            consumingBrightnessDecrement = false
            return true
        end
        return false
    end

    if not event:getFlags().shift then
        return false
    end

    if not consumingBrightnessDecrement then
        toggleAppearance()
    end
    consumingBrightnessDecrement = true
    return true
end

function appearanceToggle.start()
    if systemKeyTap then
        systemKeyTap:stop()
    end
    consumingBrightnessDecrement = false
    systemKeyTap = hs.eventtap.new(
        { hs.eventtap.event.types.systemDefined },
        handleSystemKey
    ):start()
end

return appearanceToggle
