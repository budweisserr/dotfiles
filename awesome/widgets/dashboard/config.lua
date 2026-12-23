local wibox = require("wibox")
local awful = require("awful")
local beautiful = require("beautiful")
local cursor = require("lib.cursor")
local dpi = beautiful.xresources.apply_dpi

local apps = require("config.apps")

local text = wibox.widget({
    text = "CONFIG",
    font = "Roboto Bold 12",
    widget = wibox.widget.textbox,
})

local icon = wibox.widget({
    markup = "<span foreground='" .. beautiful.misc1 .. "'>漣</span>",
    font = beautiful.glyph_font .. " 24",
    forced_width = 24,
    widget = wibox.widget.textbox,
})

local container = wibox.widget({
    nil,
    {
        icon,
        text,
        spacing = dpi(16),
        layout = wibox.layout.fixed.horizontal,
    },
    nil,
    expand = "none",
    forced_height = dpi(51),
    layout = wibox.layout.align.horizontal,
})

container:connect_signal("button::press", function()
    awesome.emit_signal("dashboard::toggle")
    awful.spawn(apps.settings, false)
end)

cursor.hand(container)

return container
