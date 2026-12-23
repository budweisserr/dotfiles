local beautiful = require("beautiful")
local wibox = require("wibox")
local dpi = beautiful.xresources.apply_dpi

local widgets = {}

awesome.connect_signal("evil::battery", function(battery)
    local icon = "<span foreground='"..beautiful.fg_dark.."'>"..battery.image.."</span>"
    local level = "<span foreground='"..beautiful.fg_dark.."'>"..battery.value.."%</span>"

    for _, widget in ipairs(widgets) do
        widget.icon.markup = icon
        widget.level.markup = level
    end
end)

return function()
    local icon_widget = wibox.widget {
        font = beautiful.glyph_font.." 10",
        widget = wibox.widget.textbox,
    }
    local level_widget = wibox.widget {
        markup = "0%",
        font = "Roboto Medium 10",
        widget = wibox.widget.textbox
    }

    widgets[#widgets + 1] = { icon = icon_widget, level = level_widget }

    return wibox.widget {
        icon_widget,
        level_widget,
        spacing = dpi(4),
        layout = wibox.layout.fixed.horizontal,
    }
end
