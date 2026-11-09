local musicBlocker = {}
local watcher

local bundleIDs = {
    ["com.apple.Music"] = true,
    ["com.apple.iTunes"] = true,
}

local function stopMusicApps()
    for bundleID in pairs(bundleIDs) do
        for _, app in ipairs(hs.application.applicationsForBundleID(bundleID) or {}) do
            app:kill9()
        end
    end
end

function musicBlocker.start()
    if watcher then
        watcher:stop()
    end

    watcher = hs.application.watcher.new(function(_, event, app)
        if event == hs.application.watcher.launching and app
            and bundleIDs[app:bundleID()] then
            app:kill9()
        end
    end):start()

    stopMusicApps()
end

return musicBlocker
