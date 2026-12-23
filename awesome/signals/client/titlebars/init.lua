--[[

Copyright (c) 2020 mut-ex <https://github.com/mut-ex>

The following code is a derivative work of the code from the awesome-wm-nice project
(https://github.com/mut-ex/awesome-wm-nice/), which is licensed MIT. This code therefore
is also licensed under the terms of the MIT License.

]]--

local beautiful = require("beautiful")
local get_colors = require("lib.border_colors")

local top = require("signals.client.titlebars.top")
local top_alternate = require("signals.client.titlebars.top-alternate")
local left = require("signals.client.titlebars.left")
local right = require("signals.client.titlebars.right")
local bottom = require("signals.client.titlebars.bottom")

local browser_classes = {
    Opera = true,
    Firefox = true,
    Zen = true,
    ["Brave-browser"] = true,
    brave = true,
}

local function add_decorations(c)
    local args = get_colors(beautiful.bg_normal)
    local cls = c.class or ""

    if browser_classes[cls] then
        top_alternate(c, args)
    else
        top(c, args)
    end

    left(c, args)
    right(c, args)
    bottom(c, args)
end

client.connect_signal("request::titlebars", add_decorations)
