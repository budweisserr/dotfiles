local wibox = require("wibox")
local gears = require("gears")
local sys = require("lib.sys")

local TEMP_PATH = "/sys/class/thermal/thermal_zone0/temp"

local widgets = {}
local previous_busy, previous_total
local last_text = ""

local function read_cpu_times()
    local stat = sys.read("/proc/stat")
    if not stat then return nil, nil end

    local user, nice, system, idle, iowait, irq, softirq, steal = stat:match(
        "^cpu%s+(%d+)%s+(%d+)%s+(%d+)%s+(%d+)%s+(%d+)%s+(%d+)%s+(%d+)%s+(%d+)"
    )
    if not user then return nil, nil end

    user, nice, system, idle = tonumber(user), tonumber(nice), tonumber(system), tonumber(idle)
    iowait = tonumber(iowait) or 0
    irq, softirq, steal = tonumber(irq) or 0, tonumber(softirq) or 0, tonumber(steal) or 0

    local busy = user + system
    local total = user + nice + system + idle + iowait + irq + softirq + steal
    return busy, total
end

local function read_cpu_temp()
    local temp = sys.number(TEMP_PATH)
    if not temp then return nil end
    return temp / 1000
end

local function update_cpu()
    local busy, total = read_cpu_times()
    if not busy then return end

    local usage
    if previous_total and total > previous_total then
        usage = 100 * (busy - previous_busy) / (total - previous_total)
    elseif total > 0 then
        usage = 100 * busy / total
    else
        usage = 0
    end

    usage = math.max(0, math.min(100, usage))
    previous_busy, previous_total = busy, total

    local text = string.format(" %.1f%% | %.0f°C ", usage, read_cpu_temp() or 0)
    last_text = text

    for _, widget in ipairs(widgets) do
        widget.text:set_text(text)
    end
end

gears.timer({
    timeout = 5,
    autostart = true,
    callback = update_cpu,
})

return function()
    local cpu_widget = wibox.widget({
        {
            id = "icon",
            text = " ",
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

    widgets[#widgets + 1] = cpu_widget

    if #widgets == 1 then
        update_cpu()
    end

    return cpu_widget
end
