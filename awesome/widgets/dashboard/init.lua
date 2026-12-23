local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")
local gears = require("gears")

local apply_borders = require("lib.borders")
local content = require("widgets.dashboard.content")
local rubato = require("lib.rubato")

local height = 663
local width = 582
local outer_padding = 24
local off_screen = width + outer_padding

local busy = false
local is_open = false

local screen = awful.screen.focused()
local screen_geometry = screen.geometry

local dashboard = wibox({
    ontop = true,
    type = "dock",
    screen = screen,
    x = off_screen,
    y = 0,
    width = screen_geometry.width,
    height = screen_geometry.height,
    bg = "#00000000",
})

local timed = rubato.timed({
    pos = off_screen,
    duration = 0.75,
    subscribed = function(pos)
        dashboard.x = pos
    end,
})

local function finish_animation(callback)
    gears.timer.start_new(timed.duration, function()
        callback()
        return false
    end)
end

function dashboard.open()
    if busy or is_open then return end
    busy = true
    is_open = true
    dashboard.visible = true
    timed.target = 0
    finish_animation(function()
        busy = false
    end)
end

function dashboard.close()
    if busy or not is_open then return end
    busy = true
    is_open = false
    timed.target = off_screen
    finish_animation(function()
        dashboard.visible = false
        busy = false
    end)
end

function dashboard.toggle()
    if is_open then
        dashboard.close()
    else
        dashboard.open()
    end
end

awesome.connect_signal("dashboard::toggle", dashboard.toggle)
awesome.connect_signal("dashboard::close", dashboard.close)

local background_top = wibox.widget({
    input_passthrough = true,
    bg = "#00000000",
    forced_width = screen_geometry.width,
    forced_height = beautiful.bar_height + 4,
})

local background_bottom = wibox.widget({
    input_passthrough = true,
    bg = "#00000000",
    forced_width = screen_geometry.width,
    forced_height = screen_geometry.height - beautiful.bar_height - 4,
})

local background_left = wibox.widget({
    input_passthrough = true,
    bg = "#00000000",
    forced_width = screen_geometry.width - width - 4,
    forced_height = height,
})

local background_right = wibox.widget({
    input_passthrough = true,
    bg = "#00000000",
    forced_width = 4,
    forced_height = height,
})

for _, background in ipairs({ background_top, background_bottom, background_left, background_right }) do
    background:connect_signal("button::press", dashboard.toggle)
end

dashboard:setup({
    background_top,
    {
        background_left,
        {
            apply_borders({
                content,
                bg = beautiful.bg_normal,
                widget = wibox.container.background,
            }, width, height, 8),
            forced_width = width,
            widget = wibox.container.background,
        },
        background_right,
        layout = wibox.layout.fixed.horizontal,
    },
    background_bottom,
    layout = wibox.layout.fixed.vertical,
})
