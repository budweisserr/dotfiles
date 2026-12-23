local awful = require("awful")
local wibox = require("wibox")
local gears = require("gears")
local beautiful = require("beautiful")
local dpi = beautiful.xresources.apply_dpi
local json = require("lib.json")
local sys = require("lib.sys")

local CURRENT_WEATHER_URL = "https://api.openweathermap.org/data/2.5/weather?q=Lviv&units=metric&appid="
local FORECAST_URL = "https://api.openweathermap.org/data/2.5/forecast?q=Lviv&units=metric&appid="

local ICONS = {
    Thunderstorm = "",
    Drizzle = "",
    Rain = "",
    Snow = "",
    Clouds = "",
}

local function get_icon(condition)
    if condition == "Clear" then
        local hour = os.date("*t").hour
        return (hour > 6 and hour < 18) and "" or ""
    end
    return ICONS[condition] or "敖"
end

local function decode_json(payload)
    if not payload or payload == "" then return nil end
    local ok, result = pcall(json.decode, payload)
    if ok and type(result) == "table" then return result end
    return nil
end

local temperature = wibox.widget({
    font = "JetBrainsMono NerdFont Bold 12",
    widget = wibox.widget.textbox,
})

local loading_indicator = wibox.widget({
    font = "Roboto Bold 12",
    markup = "Loading weather data...",
    align = "center",
    widget = wibox.widget.textbox,
})

local description = wibox.widget({
    font = "JetBrainsMono NerdFont 10",
    widget = wibox.widget.textbox,
})

local icon_widget = wibox.widget({
    font = beautiful.glyph_font .. " 34",
    forced_width = dpi(54),
    forced_height = dpi(54),
    align = "center",
    valign = "center",
    widget = wibox.widget.textbox,
})

local weather_widget = wibox.widget({
    icon_widget,
    {
        nil,
        {
            temperature,
            description,
            layout = wibox.layout.fixed.vertical,
        },
        expand = "none",
        layout = wibox.layout.align.vertical,
    },
    spacing = dpi(16),
    layout = wibox.layout.fixed.horizontal,
})

local forecasts = {}
local forecast_widget = wibox.widget({
    spacing = 24,
    layout = wibox.layout.fixed.horizontal,
})

for i = 1, 4 do
    local f = {
        time = wibox.widget({
            font = "Roboto Medium 11",
            align = "center",
            widget = wibox.widget.textbox,
        }),
        icon = wibox.widget({
            font = beautiful.glyph_font .. " 26",
            forced_width = dpi(44),
            forced_height = dpi(64),
            align = "center",
            widget = wibox.widget.textbox,
        }),
        temp = wibox.widget({
            font = "Roboto Regular 10",
            align = "center",
            widget = wibox.widget.textbox,
        }),
    }

    forecasts[i] = f
    forecast_widget:add(wibox.widget({
        f.time,
        f.icon,
        f.temp,
        spacing = -12,
        layout = wibox.layout.fixed.vertical,
    }))
end

local function update_weather_widget(_, stdout)
    local result = decode_json(stdout)
    if not result or not result.main or not result.weather or not result.weather[1] then
        return
    end

    loading_indicator.visible = false

    local weather = result.weather[1]
    temperature.markup = "<span foreground='" .. beautiful.fg_normal .. "'>" .. tostring(result.main.temp) .. " °C</span>"
    description.markup = "<span foreground='" .. beautiful.fg_normal .. "'>" .. tostring(weather.description) .. "</span>"
    icon_widget.markup = "<span foreground='" .. beautiful.fg_normal .. "'>" .. get_icon(weather.main) .. "</span>"
end

local function update_forecast_widget(_, stdout)
    local result = decode_json(stdout)
    if not result or not result.list then return end

    for i = 1, math.min(4, #result.list) do
        local entry = result.list[i]
        local f = forecasts[i]

        f.time.markup = "<span foreground='" .. beautiful.fg_normal .. "'>" ..
            string.match(tostring(entry.dt_txt), "%d%d:%d%d") .. "</span>"
        f.temp.markup = "<span foreground='" .. beautiful.fg_normal .. "'>" ..
            (math.floor(entry.main.temp * 10) / 10) .. " °C</span>"
        f.icon.markup = "<span foreground='" .. beautiful.fg_normal .. "'>" ..
            get_icon(entry.weather[1].main) .. "</span>"
    end
end

local api_key_path = awful.util.getdir("config") .. "widgets/dashboard/weather/openweathermap.txt"
local api_key = (sys.read(api_key_path) or ""):gsub("\n", "")

gears.timer.start_new(8, function()
    awful.widget.watch({
        "curl", "-X", "GET", CURRENT_WEATHER_URL .. api_key,
    }, 1800, update_weather_widget, weather_widget)
    awful.widget.watch({
        "curl", "-X", "GET", FORECAST_URL .. api_key,
    }, 1800, update_forecast_widget, forecast_widget)
end)

return wibox.widget({
    nil,
    {
        loading_indicator,
        {
            nil,
            weather_widget,
            expand = "none",
            layout = wibox.layout.align.horizontal,
        },
        forecast_widget,
        spacing = dpi(12),
        layout = wibox.layout.fixed.vertical,
    },
    expand = "none",
    layout = wibox.layout.align.vertical,
})
