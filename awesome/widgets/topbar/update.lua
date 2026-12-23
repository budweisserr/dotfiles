local wibox = require("wibox")
local beautiful = require("beautiful")
local naughty = require("naughty")

local widgets = {}
local notified = false

awesome.connect_signal("evil::updates", function(updates)
    if updates > 0 then
        if not notified then
            local notify_text = updates.. " new update available."

            if updates > 1 then
                notify_text = updates.. " new updates available."
            end

            naughty.notify({title = "System", text = notify_text})
        end

        notified = true
    else
        notified = false
    end

    for _, widget in ipairs(widgets) do
        widget.notify.visible = updates > 0
    end
end)

return function()
    local notify_widget = wibox.widget {
        markup = "<span foreground='"..beautiful.highlight.."'></span>",
        font = "FiraCode NerdFont 12",
        visible = false,
        widget = wibox.widget.textbox
    }

    local update_widget = wibox.widget {
        {
            markup = "<span foreground='"..beautiful.fg_dark.."'></span>",
            font = "JetBrainsMono NerdFont 10",
            forced_width = 16,
            widget = wibox.widget.textbox
        },
        {
            notify_widget,
            left = 6,
            top = -7,
            widget = wibox.container.margin
        },
        layout = wibox.layout.stack
    }

    widgets[#widgets + 1] = { notify = notify_widget }

    return update_widget
end
