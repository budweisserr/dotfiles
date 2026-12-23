local wibox = require("wibox")
local beautiful = require("beautiful")
local cursor = require("lib.cursor")

local button = {}

function button.create_image(image, image_hover)
    local image_widget = wibox.widget({
        image = image,
        widget = wibox.widget.imagebox,
    })

    image_widget:connect_signal("mouse::enter", function()
        image_widget.image = image_hover
    end)
    image_widget:connect_signal("mouse::leave", function()
        image_widget.image = image
    end)
    cursor.hand(image_widget)

    return image_widget
end

function button.create_image_onclick(image, image_hover, onclick)
    local widget = wibox.widget({
        button.create_image(image, image_hover),
        widget = wibox.container.background,
    })

    widget:connect_signal("button::press", onclick)
    return widget
end

function button.create_text(color, color_hover, text, font_size, onclick)
    local text_widget = wibox.widget({
        font = beautiful.glyph_font .. " " .. font_size,
        align = "center",
        valign = "center",
        markup = "<span foreground='" .. color .. "'>" .. text .. "</span>",
        forced_width = font_size + 4,
        widget = wibox.widget.textbox,
    })

    text_widget:connect_signal("mouse::enter", function()
        text_widget.markup = "<span foreground='" .. color_hover .. "'>" .. text .. "</span>"
    end)
    text_widget:connect_signal("mouse::leave", function()
        text_widget.markup = "<span foreground='" .. color .. "'>" .. text .. "</span>"
    end)
    cursor.hand(text_widget)

    if onclick ~= nil then
        text_widget:connect_signal("button::press", onclick)
    end

    return text_widget
end

return button
