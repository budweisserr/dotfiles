local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")
local dpi = require("beautiful.xresources").apply_dpi

local color_solid = beautiful.bg_normal

local widget = function(inner_widget)
    return wibox.widget {
        widget = wibox.container.margin,
        top = dpi(beautiful.bar_item_padding + 2),
        bottom = dpi(beautiful.bar_item_padding + 2),
        left = dpi(6),
        right = dpi(6),
        {
            inner_widget,
            layout = wibox.layout.fixed.horizontal
        }
    }
end

local session = require("widgets.topbar.session")
local taglist = require("widgets.topbar.taglist")
local battery = require("widgets.topbar.battery")
local keyboard = require("widgets.topbar.keyboard")
local cpu = require("widgets.topbar.cpu")
local ram = require("widgets.topbar.ram")
local clock = require("widgets.topbar.clock")
local tasklist = require("widgets.topbar.tasklist")
local launcher = require("widgets.topbar.launcher")
local update = require("widgets.topbar.update")

beautiful.systray_icon_spacing = dpi(12)

awful.screen.connect_for_each_screen(function(s)
    local systray = wibox.widget.systray()

    s.topbar = awful.wibar({
        screen = s,
        position = beautiful.bar_position,
        height = beautiful.bar_height,
        type = "dock",
        bg = color_solid,

    })

    local bar_taglist = taglist.init(s)
    local bar_tasklist = tasklist.init(s)

    s.topbar:setup {
        layout = wibox.layout.align.horizontal,
        spacing = dpi(10),
        expand = "none",
        {
            widget(session()),
            bar_taglist,
            spacing = dpi(6),
            layout = wibox.layout.fixed.horizontal,
        },
        {
            bar_tasklist,
            layout = wibox.layout.fixed.horizontal,
        },
        {
            widget(cpu()),
            widget(ram()),
            widget(battery()),
            widget(keyboard()),
            widget(wibox.widget {
                widget = wibox.container.margin,
                top = dpi(1),
                bottom = dpi(1),
                {
                    systray,
                    layout = wibox.layout.fixed.horizontal,
                }
            }),
            widget(update()),
            widget(clock()),
            widget(launcher()),
            layout = wibox.layout.fixed.horizontal,
        }
    }
end)
