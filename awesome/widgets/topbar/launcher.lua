local awful = require("awful")
local beautiful = require("beautiful")

local button = require("lib.button")

return function()
    return button.create_text(beautiful.fg_dark, beautiful.fg_focus, "", 14, function()
        awful.spawn(os.getenv("HOME") .. "/.config/rofi/launch.sh", false)
    end)
end
