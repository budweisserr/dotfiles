--[[

Copyright (c) 2020 mut-ex <https://github.com/mut-ex>

The following code is a derivative work of the code from the awesome-wm-nice project
(https://github.com/mut-ex/awesome-wm-nice/), which is licensed MIT. This code therefore
is also licensed under the terms of the MIT License.

]]--

local gears = require("gears")
local cairo = require("lgi").cairo
local beautiful = require("beautiful")

local stroke_inner_bottom_lighten_mul = 0.4
local stroke_inner_sides_lighten_mul = 0.4
local stroke_outer_top_darken_mul = 0.7

local function gradient(color_1, color_2, height, offset_1, offset_2)
    local fill_pattern = cairo.Pattern.create_linear(0, 0, 0, height)
    local r, g, b, a = gears.color.parse_color(color_1)
    fill_pattern:add_color_stop_rgba(offset_1 or 0, r, g, b, a)
    r, g, b, a = gears.color.parse_color(color_2)
    fill_pattern:add_color_stop_rgba(offset_2 or 1, r, g, b, a)
    return fill_pattern
end

local function relative_luminance(color)
    local r, g, b = gears.color.parse_color(color)
    local function from_srgb(u)
        return u <= 0.0031308 and 25 * u / 323 or
            math.pow(((200 * u + 11) / 211), 12 / 5)
    end
    return 0.2126 * from_srgb(r) + 0.7152 * from_srgb(g) + 0.0722 * from_srgb(b)
end

local function rel_lighten(lum) return lum * 90 + 10 end
local function rel_darken(lum) return -(lum * 70) + 100 end

local function color_lighten(color, amount)
    local r, g, b = gears.color.parse_color(color)
    r = math.min(255, 255 * r + math.floor(2.55 * amount))
    g = math.min(255, 255 * g + math.floor(2.55 * amount))
    b = math.min(255, 255 * b + math.floor(2.55 * amount))
    return ("#%02x%02x%02x"):format(r, g, b)
end

local function color_darken(color, amount)
    local r, g, b = gears.color.parse_color(color)
    r = math.max(0, 255 * r - math.floor(255 * r * (amount / 100)))
    g = math.max(0, 255 * g - math.floor(255 * g * (amount / 100)))
    b = math.max(0, 255 * b - math.floor(255 * b * (amount / 100)))
    return ("#%02x%02x%02x"):format(r, g, b)
end

local color_cache = {}

local function get_colors(client_color)
    if color_cache[client_color] then
        return color_cache[client_color]
    end

    local function lighten(amount)
        return color_lighten(client_color, amount)
    end

    local function darken(amount)
        return color_darken(client_color, amount)
    end

    local luminance = relative_luminance(client_color)
    local lighten_amount = rel_lighten(luminance)
    local darken_amount = rel_darken(luminance)

    local colors = {
        client_color = client_color,

        stroke_color_inner_top = lighten(lighten_amount),
        stroke_color_inner_sides = lighten(lighten_amount * stroke_inner_sides_lighten_mul),
        stroke_color_inner_bottom = lighten(lighten_amount * stroke_inner_bottom_lighten_mul),

        stroke_color_outer_top = darken(darken_amount * stroke_outer_top_darken_mul),
        stroke_color_outer_sides = darken(darken_amount),
        stroke_color_outer_bottom = darken(darken_amount),
        background_fill_top = gradient(client_color, client_color, beautiful.titlebar_height, 0, 0.5),
    }

    color_cache[client_color] = colors
    return colors
end

return get_colors
