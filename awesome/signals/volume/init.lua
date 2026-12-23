local awful = require("awful")
local gears = require("gears")

local refresh_pending = false

local function refresh()
    awful.spawn.easy_async({ "pamixer", "--get-volume", "--get-mute" }, function(stdout)
        local is_muted, volume = string.match(stdout or "", "(%a+)%s+(%d+)")
        if not volume then return end

        local v = tonumber(volume) or 0
        local muted = is_muted == "true"

        local icon
        if muted then
            icon = "󰝟"
        elseif v == 0 then
            icon = "󰖁"
        elseif v <= 50 then
            icon = "󰕿"
        else
            icon = "󰕾"
        end

        awesome.emit_signal("evil::volume", {
            value = v,
            is_muted = muted,
            image = icon,
        })
    end)
end

-- Batch bursts of pactl events into one pamixer query.
local function schedule_refresh()
    if refresh_pending then return end
    refresh_pending = true
    gears.timer.delayed_call(function()
        refresh_pending = false
        refresh()
    end)
end

refresh()

awesome.connect_signal("volume::refresh", schedule_refresh)

awful.spawn.with_line_callback({ "pactl", "subscribe" }, {
    stdout = function(line)
        if line:match("sink") then
            schedule_refresh()
        end
    end,
})
