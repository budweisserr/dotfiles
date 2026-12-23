local watch = require("awful.widget.watch")

local UPDATE_INTERVAL = 500

local function count_packages(stdout)
    local count = 0
    for line in (stdout or ""):gmatch("[^\r\n]+") do
        if line:match("%S") then count = count + 1 end
    end
    return count
end

watch({ "xbps-install", "-un" }, UPDATE_INTERVAL, function(_, stdout)
    awesome.emit_signal("evil::updates", count_packages(stdout))
end, nil)
