local wibox = require("wibox")
local beautiful = require("beautiful")
local keyboardlayout = require("awful.widget.keyboardlayout")

local widgets = {}

local function current_layout_code()
    local layouts = keyboardlayout.get_groups_from_group_names(awesome.xkb_get_group_names())
    if not layouts or #layouts == 0 then return "" end

    local index = (awesome.xkb_get_layout_group() or 0) + 1
    local group = layouts[index] or layouts[1]
    return group and group.file or ""
end

local function refresh()
    local layout = current_layout_code()
    local text_markup = "<span foreground='" .. beautiful.fg_normal .. "'>" .. layout:upper() .. "</span>"
    local icon_markup = "<span foreground='" .. beautiful.fg_normal .. "'> </span>"

    for _, widget in ipairs(widgets) do
        widget.text:set_markup(text_markup)
        widget.icon:set_markup(icon_markup)
    end
end

awesome.connect_signal("xkb::group_changed", refresh)
awesome.connect_signal("xkb::map_changed", refresh)

return function()
    local layout_icon_widget = wibox.widget({
        font = beautiful.icon_font or "Font Awesome 5 Free Solid 9",
        align = "center",
        valign = "center",
        widget = wibox.widget.textbox,
    })

    local layout_text_widget = wibox.widget({
        font = beautiful.font or "Roboto Medium 10",
        align = "center",
        valign = "center",
        widget = wibox.widget.textbox,
    })

    widgets[#widgets + 1] = { icon = layout_icon_widget, text = layout_text_widget }
    refresh()

    return wibox.widget({
        layout_icon_widget,
        layout_text_widget,
        spacing = beautiful.spacing or 4,
        layout = wibox.layout.fixed.horizontal,
    })
end
