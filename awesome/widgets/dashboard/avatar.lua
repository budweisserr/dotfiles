local wibox = require("wibox")
local beautiful = require("beautiful")
local gears = require("gears")
local awful = require("awful")

local dpi = beautiful.xresources.apply_dpi

local avatar = wibox.widget({
    {
        image = beautiful.avatar,
        widget = wibox.widget.imagebox,
    },
    shape = function(cr, width, height)
        gears.shape.rounded_rect(cr, width, height, dpi(200))
    end,
    widget = wibox.container.background,
})

local username = wibox.widget({
    markup = '<span foreground="' .. beautiful.highlight .. '">bud</span>@<span foreground="' .. beautiful.highlight .. '">linux</span>',
    font = "JetBrainsMono NerdFont 12",
    widget = wibox.widget.textbox,
})

local uptime = wibox.widget({
    text = "up 0 minutes",
    font = "Roboto Regular 10",
    widget = wibox.widget.textbox,
})

awful.widget.watch({ "uptime", "-p" }, 60, function(_, stdout)
    uptime.text = (stdout or ""):gsub("^%s*(.-)%s*$", "%1")
end)

return wibox.widget({
    {
        avatar,
        {
            nil,
            {
                username,
                uptime,
                spacing = dpi(2),
                layout = wibox.layout.fixed.vertical,
            },
            nil,
            expand = "none",
            layout = wibox.layout.align.vertical,
        },
        spacing = dpi(16),
        layout = wibox.layout.fixed.horizontal,
    },
    forced_height = dpi(56),
    forced_width = dpi(230),
    widget = wibox.container.background,
})
