local gears = require("gears")
local sys = require("lib.sys")

local battery_icons = {
    [0] = "󰁺",
    "󰁻",
    "󰁼",
    "󰁽",
    "󰁾",
    "󰁿",
    "󰂀",
    "󰂁",
    "󰂂",
    "󰁹",
    "󰁹",
}

local last_battery_check = os.time()
local warning_displayed = false

local function read_batteries()
    local batteries = {}
    for index = 0, 15 do
        local path = "/sys/class/power_supply/BAT" .. index
        local capacity = sys.number(path .. "/capacity")
        if capacity then
            local status = (sys.read(path .. "/status") or ""):gsub("%s+$", "")
            batteries[#batteries + 1] = { status = status, charge = capacity }
        end
    end
    return batteries
end

local function update_battery()
    local batteries = read_batteries()
    if #batteries == 0 then return end

    local charging = false
    local charge = 0
    for _, battery in ipairs(batteries) do
        if battery.status == "Charging" then charging = true end
        charge = charge + battery.charge
    end
    charge = math.floor(charge / #batteries)

    local icon
    if charging then
        icon = "󰂄"
    else
        icon = battery_icons[math.min(math.floor(charge / 10), 10)]

        if charge < 10 then
            -- Warn every 5 minutes below 10%, or immediately below 3%.
            if os.difftime(os.time(), last_battery_check) > 300 or not warning_displayed or charge < 3 then

                last_battery_check = os.time()
                warning_displayed = true
                awesome.emit_signal("evil::battery_warning", charge)
            end
        end
    end

    awesome.emit_signal("evil::battery", {
        value = charge,
        image = icon,
    })
end

gears.timer.delayed_call(update_battery)

gears.timer({
    timeout = 10,
    autostart = true,
    callback = update_battery,
})
