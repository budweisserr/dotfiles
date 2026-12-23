local awful = require("awful")
local gears = require("gears")
local beautiful = require("beautiful")

awful.layout.append_default_layouts({
    awful.layout.suit.tile,
    awful.layout.suit.floating,
})

local function rounded_shape(cr, width, height)
    gears.shape.rounded_rect(cr, width, height, beautiful.border_radius or 0)
end

local function rectangle_shape(cr, width, height)
    gears.shape.rectangle(cr, width, height)
end

local function update_corner_shape(c)
    if c.fullscreen or c.maximized then
        c.shape = rectangle_shape
    else
        c.shape = rounded_shape
    end
end

client.connect_signal("property::fullscreen", update_corner_shape)
client.connect_signal("property::maximized", update_corner_shape)

client.connect_signal("property::geometry", function(c)
    if c.fullscreen or c.maximized then return end
    local wa = c.screen.workarea
    if c.y < wa.y then
        c:geometry({ y = wa.y })
    end
end)

client.connect_signal("focus", function(c)
    c:raise()
end)
