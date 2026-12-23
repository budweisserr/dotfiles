local awful = require("awful")
local gears = require("gears")

local function parse_percent(stdout)
    local percent = string.match(stdout or "", "%d+%%")
    if not percent then return nil end
    return tonumber(string.match(percent, "%d+"))
end

local function refresh()
    awful.spawn.easy_async({ "brightnessctl", "info" }, function(stdout)
        local value = parse_percent(stdout)
        if not value then return end

        awesome.emit_signal("evil::brightness", {
            value = value,
            image = "󰃠",
        })
    end)
end

refresh()

awesome.connect_signal("brightness::refresh", refresh)

gears.timer({
    timeout = 30,
    autostart = true,
    callback = refresh,
})
