local wibox = require("wibox")
local beautiful = require("beautiful")
local gears = require("gears")

local button = require("lib.button")

local calendar = {}

local cal = wibox.widget({
    date = os.date("*t"),
    font = "Roboto Regular 11",
    spacing = 4,
    fn_embed = function(widget, flag, date)
        local fg = beautiful.fg_dark
        widget.markup = widget.text
        widget.align = "center"

        if flag == "focus" and date.month == os.date("*t").month then
            widget:set_markup("<b>" .. widget:get_text() .. "</b>")
            return wibox.widget({
                widget,
                bg = beautiful.green,
                fg = beautiful.bg_normal,
                shape = function(cr, width, height)
                    gears.shape.rounded_rect(cr, width, height, 4)
                end,
                widget = wibox.container.background,
            })
        elseif flag == "header" then
            fg = beautiful.highlight
            widget.font = "Roboto Medium 12"
        elseif flag == "weekday" then
            widget:set_markup("<b>" .. string.upper(widget:get_text()) .. "</b>")
        end

        return wibox.widget({
            widget,
            fg = fg,
            widget = wibox.container.background,
        })
    end,
    widget = wibox.widget.calendar.month,
})

local function shift_month(delta)
    local date = cal:get_date()
    date.month = date.month + delta
    cal:set_date(nil)
    cal:set_date(date)
end

local calendar_widget = wibox.widget({
    {
        nil,
        button.create_image_onclick(beautiful.previous_grey_icon, beautiful.previous_icon, function()
            shift_month(-1)
        end),
        nil,
        forced_width = 30,
        expand = "none",
        layout = wibox.layout.align.vertical,
    },
    cal,
    {
        nil,
        button.create_image_onclick(beautiful.next_grey_icon, beautiful.next_icon, function()
            shift_month(1)
        end),
        nil,
        forced_width = 30,
        expand = "none",
        layout = wibox.layout.align.vertical,
    },
    expand = "none",
    layout = wibox.layout.align.horizontal,
})

calendar_widget.reset = function()
    cal:set_date(nil)
    cal:set_date(os.date("*t"))
end

return calendar_widget
