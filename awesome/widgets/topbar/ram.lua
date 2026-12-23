local wibox = require("wibox")
local gears = require("gears")
local sys = require("lib.sys")

local widgets = {}
local last_text = ""

local function read_memory_mb()
    local meminfo = sys.read("/proc/meminfo")
    if not meminfo then return nil, nil end

    local total_kb = tonumber(meminfo:match("MemTotal:%s+(%d+)"))
    local available_kb = tonumber(meminfo:match("MemAvailable:%s+(%d+)"))
    if not total_kb or not available_kb then return nil, nil end

    local used_mb = math.floor((total_kb - available_kb) / 1024)
    local total_mb = math.floor(total_kb / 1024)
    return used_mb, total_mb
end

local function update_ram()
    local used_mb, total_mb = read_memory_mb()
    if not used_mb then return end

    local text = string.format(" %dMB/%dMB ", used_mb, total_mb)
    last_text = text

    for _, widget in ipairs(widgets) do
        widget.text:set_text(text)
    end
end

gears.timer({
    timeout = 5,
    autostart = true,
    callback = update_ram,
})

return function()
    local ram_widget = wibox.widget({
        {
            id = "icon",
            text = " ",
            font = "Font Awesome 5 Free Solid 9",
            widget = wibox.widget.textbox,
        },
        {
            id = "text",
            text = last_text,
            widget = wibox.widget.textbox,
        },
        layout = wibox.layout.fixed.horizontal,
    })

    widgets[#widgets + 1] = ram_widget

    if #widgets == 1 then
        update_ram()
    end

    return ram_widget
end
