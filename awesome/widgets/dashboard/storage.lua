local watch = require("awful.widget.watch")
local wibox = require("wibox")
local beautiful = require("beautiful")
local dpi = beautiful.xresources.apply_dpi

local function create_disk_row(disk)
    if not disk then return nil end

    local free_gb = math.floor((disk.size - disk.used) / 1024 / 1024)

    return wibox.widget({
        {
            markup = "<span foreground='" .. beautiful.fg_dark .. "'>" .. disk.mount .. "</span>",
            font = "JetBrainsMono NerdFont Bold 10",
            align = "center",
            widget = wibox.widget.textbox,
        },
        {
            {
                min_value = 0,
                max_value = 100,
                value = disk.perc,
                start_angle = 3 * math.pi / 2,
                bg = beautiful.misc2,
                colors = { beautiful.yellow },
                rounded_edge = true,
                thickness = 10,
                widget = wibox.container.arcchart,
            },
            {
                markup = "<span foreground='" .. beautiful.fg_dark .. "'>" .. disk.perc .. "%</span>",
                font = "Roboto Bold 10",
                align = "center",
                widget = wibox.widget.textbox,
            },
            forced_height = 54,
            layout = wibox.layout.stack,
        },
        {
            markup = "<span foreground='" .. beautiful.fg_dark .. "'>" .. free_gb .. " GB free</span>",
            align = "center",
            font = "Roboto Medium 9",
            widget = wibox.widget.textbox,
        },
        spacing = 8,
        layout = wibox.layout.fixed.vertical,
    })
end

local function worker()
    local mounts = { "/" }
    local timeout = 60
    local disks = {}

    local content = wibox.layout.fixed.horizontal()
    content.spacing = dpi(48)

    watch({ "df" }, timeout, function(widget, stdout)
        -- Match `df | tail -n +4` by skipping the header and first two rows.
        local line_index = 0
        for line in (stdout or ""):gmatch("[^\r\n]+") do
            line_index = line_index + 1
            if line_index >= 4 then
                local filesystem, size, used, avail, perc, mount = line:match(
                    "([%p%w]+)%s+([%d%w]+)%s+([%d%w]+)%s+([%d%w]+)%s+([%d]+)%%%s+([%p%w]+)"
                )
                if mount then
                    disks[mount] = {
                        filesystem = filesystem,
                        size = size,
                        used = used,
                        avail = avail,
                        perc = perc,
                        mount = mount,
                    }
                    if mount == mounts[1] then
                        widget.value = tonumber(perc)
                    end
                end
            end
        end

        content:reset()
        for _, mount in ipairs(mounts) do
            local row = create_disk_row(disks[mount])
            if row then content:add(row) end
        end
    end, content)

    return wibox.widget({
        nil,
        content,
        expand = "none",
        layout = wibox.layout.align.horizontal,
    })
end

return setmetatable({}, {
    __call = function(_, ...)
        return worker(...)
    end,
})
