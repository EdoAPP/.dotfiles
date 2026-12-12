-- Match the app bundle on disk, even if its process has a different name.
local apps = {
    a = "T3 Code (Nightly)",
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

local function toggle(name)
    local front = hs.application.frontmostApplication()
    local path = front and front:path()
    if path and path:match("([^/]+)%.app$") == name then
        front:hide()
    elseif not hs.application.launchOrFocus(name) then
        hs.alert.show("Could not open " .. name)
    end
end

for key, name in pairs(apps) do
    hs.hotkey.bind({"alt"}, key, function() toggle(name) end)
end
