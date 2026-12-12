-- Match the app bundle on disk, even if its process has a different name.
local t3 = "T3 Code (Nightly)"
local apps = {
    a = t3,
    b = "Google Chrome",
    c = "Zed",
    d = "Figma",
    l = "Linear",
    m = "Music",
    n = "Notes",
    s = "Slack",
    t = "Ghostty",
    w = "WhatsApp",
    x = "IINA",
}

-- Send a macOS open/reopen event even when T3 is running without a window.
local function openT3()
    local path = "/Applications/" .. t3 .. ".app"
    if not hs.fs.attributes(path) then
        path = hs.application.pathForBundleID("com.t3tools.t3code")
    end
    local function failed()
        hs.alert.show("Could not open " .. t3)
    end
    if not path or path == "" then return failed() end

    -- A Hammerspoon started by T3's terminal can inherit this Electron flag.
    -- Leaving it set starts T3 as a Node process that exits without a window.
    local task = hs.task.new("/usr/bin/env", function(status)
        if status ~= 0 then failed() end
    end, {"-u", "ELECTRON_RUN_AS_NODE", "/usr/bin/open", path})
    if not task or not task:start() then failed() end
end

local function toggle(name)
    local front = hs.application.frontmostApplication()
    local path = front and front:path()
    local active = path and path:match("([^/]+)%.app$") == name
    if active and (name ~= t3 or front:focusedWindow()) then
        front:hide()
    elseif name == t3 then
        openT3()
    elseif not hs.application.launchOrFocus(name) then
        hs.alert.show("Could not open " .. name)
    end
end

for key, name in pairs(apps) do
    hs.hotkey.bind({"alt"}, key, function() toggle(name) end)
end
