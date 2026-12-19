local gap = 24 -- Outer margin in points. Adjacent tiles share an edge.
local step = 0.05 -- Resize by 5% of the usable screen on each axis.
local mods = {"ctrl", "alt"}
local floor = math.floor
local min, max = math.min, math.max

local function focused()
    if not hs.accessibilityState() then
        hs.alert.show("Allow Hammerspoon to control windows in System Settings")
        return
    end
    local win = hs.window.focusedWindow()
    if not win or win:isFullScreen() then return end
    local screen = win:screen()
    if not screen then return end
    local s = screen:frame()
    return win, {x = s.x + gap, y = s.y + gap, w = s.w - 2*gap, h = s.h - 2*gap}
end

local function bind(key, action, repeatable)
    local function run()
        local win, area = focused()
        if win then action(win, area, win:frame()) end
    end
    hs.hotkey.bind(mods, key, run, nil, repeatable and run or nil)
end

-- Round the boundaries together so odd screen widths don't introduce gaps.
local function tile(area, left, top, right, bottom)
    local x, y = floor(area.w * left), floor(area.h * top)
    return {
        x = area.x + x, y = area.y + y,
        w = floor(area.w * right) - x, h = floor(area.h * bottom) - y,
    }
end

local function side(right)
    return function(win, area, frame)
        local function target(width)
            if right then return tile(area, 1-width, 0, 1, 1) end
            return tile(area, 0, 0, width, 1)
        end
        -- Compare with the current frame so dragging a window resets the cycle.
        local widths = {1/2, 2/3, 1/3}
        local nextWidth = widths[1]
        for i, width in ipairs(widths) do
            local t = target(width)
            if math.abs(frame.x-t.x) < 2 and math.abs(frame.y-t.y) < 2
                and math.abs(frame.w-t.w) < 2 and math.abs(frame.h-t.h) < 2 then
                nextWidth = widths[i % #widths + 1]
                break
            end
        end
        win:setFrame(target(nextWidth), 0)
    end
end

bind("h", side(false))
bind("l", side(true))

local tiles = {
    j = {0, 1/2, 1, 1},
    y = {0, 0, 1/2, 1/2},
    o = {1/2, 0, 1, 1/2},
    n = {0, 1/2, 1/2, 1},
    ["."] = {1/2, 1/2, 1, 1},
    g = {1/6, 1/24, 5/6, 23/24},
    ["return"] = {0, 0, 1, 1},
}
for key, bounds in pairs(tiles) do
    bind(key, function(win, area)
        win:setFrame(tile(area, table.unpack(bounds)), 0)
    end)
end

bind("c", function(win, area, frame)
    win:setTopLeft({
        x = floor(area.x + (area.w-frame.w)/2),
        y = floor(area.y + (area.h-frame.h)/2),
    })
end)

local function resize(direction)
    return function(win, area, frame)
        local function axis(start, length, pos, size)
            local new = min(length, max(1, size + direction * floor(length*step)))
            local centered = pos + floor(size/2) - floor(new/2)
            return max(start, min(start+length-new, centered)), new
        end
        local x, w = axis(area.x, area.w, frame.x, frame.w)
        local y, h = axis(area.y, area.h, frame.y, frame.h)
        win:setFrame({x = x, y = y, w = w, h = h}, 0)
    end
end
bind("=", resize(1), true)
bind("-", resize(-1), true)

-- Bind directly: showing the desktop shouldn't require a focused window.
hs.hotkey.bind(mods, "d", hs.spaces.toggleShowDesktop)
