local beautiful = require("beautiful")
local gears = require("gears")
local awful = require("awful")
local wibox = require("wibox")

local function set_wallpaper(s)

	if beautiful.wallpaper then
		awful.wallpaper({
			screen = s,
			widget = {
				{
					image = beautiful.wallpaper,
					resize = true,
					widget = wibox.widget.imagebox,
				},
				valign = "center",
				halign = "center",
				tiled = false,
				widget = wibox.container.tile,
			},
		})
	end
end

screen.connect_signal("property::geometry", set_wallpaper)

-- Move clients off a screen before Awesome removes its tags.
tag.connect_signal("request::screen", function(t)
	local target = nil
	for s in screen do
		if s ~= t.screen and s.selected_tag then
			target = s.selected_tag
			break
		end
	end

	if not target then return end

	for _, c in ipairs(t:clients()) do
		if c.valid then
			c:move_to_tag(target)
		end
	end
end)

awful.screen.connect_for_each_screen(function(s)

	set_wallpaper(s)
end)
