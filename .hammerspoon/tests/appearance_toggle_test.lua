local callback
local taps = {}
local scripts = {}
local alerts = {}
local scriptSuccess = true
local scriptResult

local mockHs = {
    alert = {
        show = function(message) alerts[#alerts + 1] = message end,
    },
    eventtap = {
        event = { types = { systemDefined = "systemDefined" } },
        new = function(types, fn)
            assert(types[1] == "systemDefined")
            callback = fn
            local tap = {
                start = function(self) self.running = true; return self end,
                stop = function(self) self.running = false; return self end,
            }
            taps[#taps + 1] = tap
            return tap
        end,
    },
    osascript = {
        applescript = function(source)
            scripts[#scripts + 1] = source
            return scriptSuccess, scriptResult
        end,
    },
}

local environment = setmetatable({ hs = mockHs }, { __index = _G })
local chunk
if setfenv then
    chunk = setfenv(assert(loadfile(".hammerspoon/appearance_toggle.lua")), environment)
else
    chunk = assert(loadfile(".hammerspoon/appearance_toggle.lua", "t", environment))
end
local appearanceToggle = chunk()

local function event(key, down, shift)
    return {
        systemKey = function()
            return { key = key, down = down }
        end,
        getFlags = function()
            return { shift = shift }
        end,
    }
end

appearanceToggle.start()
assert(taps[1].running)
assert(not callback(event("BRIGHTNESS_DOWN", true, false)))
assert(not callback(event("BRIGHTNESS_UP", true, true)))
assert(#scripts == 0, "Unmodified brightness and other system keys must pass through")

assert(callback(event("BRIGHTNESS_DOWN", true, true)))
assert(#scripts == 1, "Shift+brightness down must toggle appearance")
assert(callback(event("BRIGHTNESS_DOWN", true, true)))
assert(#scripts == 1, "A held key must not toggle repeatedly")
assert(callback(event("BRIGHTNESS_DOWN", false, false)))
assert(not callback(event("BRIGHTNESS_DOWN", false, false)))

scriptSuccess = false
scriptResult = "Automation denied"
assert(callback(event("BRIGHTNESS_DOWN", true, true)))
assert(alerts[1]:find("Automation denied", 1, true))
assert(callback(event("BRIGHTNESS_DOWN", false, false)))

local previousTap = taps[1]
appearanceToggle.start()
assert(not previousTap.running, "Restart must stop the previous event tap")
assert(taps[2].running, "Restart must start a new event tap")

print("Appearance toggle tests passed")
