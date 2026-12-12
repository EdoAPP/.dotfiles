require("apps")
require("windows")

-- Watch the real directory because ~/.hammerspoon can be a symlink.
local root = hs.fs.pathToAbsolute(hs.configdir)
local files = {"init.lua", "apps.lua", "windows.lua"}
local reload = hs.timer.delayed.new(0.6, function()
    -- Keep the current bindings if a synced edit is incomplete or invalid.
    for _, file in ipairs(files) do
        local chunk, err = loadfile(root .. "/" .. file)
        if not chunk then
            hs.alert.show("Hammerspoon reload skipped: " .. err)
            return
        end
    end
    hs.reload()
end)

configWatcher = hs.pathwatcher.new(root, function(paths)
    for _, path in ipairs(paths) do
        for _, file in ipairs(files) do
            if path == root .. "/" .. file then
                reload:start()
                return
            end
        end
    end
end):start()
