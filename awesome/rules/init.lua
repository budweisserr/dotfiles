local awful = require("awful")
local gears = require("gears")
local ruled = require("ruled")

ruled.client.connect_signal("request::rules", function()
    ruled.client.append_rule({
        id = "global",
        rule = {},
        properties = {
            focus = awful.client.focus.filter,
            raise = true,
            screen = awful.screen.preferred,
            -- Float all clients by default; placement only moves, never resizes.
            floating = true,
            size_hints_honor = true,
            placement = awful.placement.no_offscreen,
        },
        callback = function(c)
            if c.class == "TelegramDesktop" and c.name == "Media viewer" then
                return
            end

            -- Wait for the app's own geometry before centering.
            gears.timer.delayed_call(function()
                if not c.valid or c.fullscreen or c.maximized then
                    return
                end

                if not c.size_hints.user_position and not c.size_hints.program_position then
                    awful.placement.centered(c, {
                        honor_workarea = true,
                        honor_padding = true,
                    })
                end
            end)
        end,
    })

    -- Native CSD clients keep their own titlebars.
    ruled.client.append_rule({
        id = "titlebars",
        rule_any = { type = { "normal", "dialog" } },
        except_any = {
            class = {
                "discord",
            },
        },
        properties = { titlebars_enabled = true },
    })

    ruled.client.append_rule({
        id = "telegram-media-viewer",
        rule = {
            class = "TelegramDesktop",
            name = "Media viewer",
        },
        properties = {
            titlebars_enabled = false,
            fullscreen = true,
        },
        callback = function(c)
            -- no_offscreen overrides fullscreen placement, so pin geometry explicitly.
            if c.screen then
                local g = c.screen.geometry
                c:geometry({ x = g.x, y = g.y, width = g.width, height = g.height })
            end
        end,
    })

    ruled.client.append_rule({
        rule = { class = "Opera" },
        properties = { maximized = true },
    })

    ruled.client.append_rule({
        rule = { class = "Firefox" },
        properties = { maximized = true },
    })

    ruled.client.append_rule({
        rule = { class = "Zen" },
        properties = { maximized = true },
    })

    ruled.client.append_rule({
        rule = {
            class = "jetbrains-.*",
            instance = "sun-awt-X11-XWindowPeer",
            name = "win.*",
        },
        properties = {
            floating = true,
            focus = true,
            focusable = false,
            ontop = true,
            placement = awful.placement.restore,
            buttons = {},
            titlebars_enabled = false,
        },
    })

    ruled.client.append_rule({
        rule = {
            class = "jetbrains-.*",
            name = "win.*",
        },
        properties = {
            titlebars_enabled = false,
        },
    })
end)
