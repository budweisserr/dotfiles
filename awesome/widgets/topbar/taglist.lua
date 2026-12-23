local awful = require("awful")
local gears = require("gears")
local beautiful = require("beautiful")
local wibox = require("wibox")

local button = require("lib.button")
local cursor = require("lib.cursor")
local mod = require("bindings.mod")

local taglist = {}

local taglist_buttons = gears.table.join(
    awful.button({}, 1, function(t) t:view_only() end),
    awful.button({ mod.super }, 1, function(t)
        if client.focus then
            client.focus:move_to_tag(t)
        end
    end),
    awful.button({}, 3, awful.tag.viewtoggle),
    awful.button({ mod.super }, 3, function(t)
        if client.focus then
            client.focus:toggle_tag(t)
        end
    end),
    awful.button({}, 4, function(t) awful.tag.viewnext(t.screen) end),
    awful.button({}, 5, function(t) awful.tag.viewprev(t.screen) end)
)

local function markup(tag)
    return "<span foreground='#aaaaaa'>  " .. tag.name .. "  </span>"
end

local function markup_hover(tag)
    return "<span foreground='#ffffff'>  " .. tag.name .. "  </span>"
end

local function update_tag(item, tag)
    item.visible = #tag:clients() > 0 or tag.selected

    local textbox = item:get_children_by_id("text_tag")[1]
    local selected_indicator = item:get_children_by_id("selected_indicator")[1]

    selected_indicator.visible = tag.selected
    textbox.markup = tag.selected and markup_hover(tag) or markup(tag)
end

function taglist.init(s)
    local widget = awful.widget.taglist({
        screen = s,
        filter = awful.widget.taglist.filter.all,
        buttons = taglist_buttons,
        widget_template = {
            {
                nil,
                {
                    font = "Roboto Medium 10",
                    id = "text_tag",
                    widget = wibox.widget.textbox,
                },
                {
                    {
                        bg = beautiful.red,
                        id = "selected_indicator",
                        widget = wibox.container.background,
                    },
                    forced_height = 1,
                    widget = wibox.container.background,
                },
                layout = wibox.layout.align.vertical,
            },
            id = "background_role",
            widget = wibox.container.background,
            create_callback = function(item, tag)
                update_tag(item, tag)
                cursor.hand(item)
            end,
            update_callback = update_tag,
        },
    })

    local new_tag_button = button.create_text(beautiful.fg_dark, beautiful.fg_normal, "", 12, function()
        local focused_screen = mouse.screen or awful.screen.focused()
        for _, tag in ipairs(focused_screen.tags) do
            if #tag:clients() == 0 then
                tag:view_only()
                break
            end
        end
    end)

    return wibox.widget({
        widget,
        new_tag_button,
        spacing = 6,
        layout = wibox.layout.fixed.horizontal,
    })
end

return taglist
