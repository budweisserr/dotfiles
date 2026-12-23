local awful = require("awful")
local gears = require("gears")

local POLL_INTERVAL = 5
local RESTORE_DELAY = 1

local busy = false
local tearfree_supported = false

local function parse_outputs(query)
    query = query or ""
    local primary = nil
    local outputs = {}
    local current = nil

    for line in query:gmatch("[^\n]+") do
        local name, state = line:match("^(%S+)%s+(%a+)")
        if name and state then
            current = nil
            if state == "connected" then
                current = {
                    name = name,
                    geometry = line:match("%d+x%d+%+%d+%+%d+"),
                    primary = line:match("%sprimary%s") ~= nil,
                }
                if current.primary then
                    primary = current
                end
                outputs[#outputs + 1] = current
            end
        elseif current then
            local tearfree = line:match("^%s*TearFree:%s*(%a+)")
            if tearfree then
                current.tearfree = tearfree
                tearfree_supported = true
            end
        end
    end

    if primary then
        for index, output in ipairs(outputs) do
            if output == primary then
                table.remove(outputs, index)
                table.insert(outputs, 1, primary)
                break
            end
        end
    end

    return outputs
end

local function needs_layout(outputs)
    local positions = {}

    for _, output in ipairs(outputs) do
        if not output.geometry then
            return true
        end

        local _, _, x, y = output.geometry:find("%+(%d+)%+(%d+)")
        local position = x .. "x" .. y
        if positions[position] then
            return true
        end
        positions[position] = true
    end

    return false
end

local function display_asleep(callback)
    awful.spawn.easy_async_with_shell(
        "for f in /sys/class/drm/card*-*/dpms; do [ -r \"$f\" ] && cat \"$f\"; done",
        function(stdout)
            stdout = stdout or ""
            callback(stdout ~= "" and not stdout:match("On"))
        end)
end

-- amdgpu DDX page flips race with GL compositors; use its TearFree path.
local function tearfree_args(outputs)
    local args = {}
    if not tearfree_supported then return args end

    for _, output in ipairs(outputs) do
        args[#args + 1] = "--output"
        args[#args + 1] = output.name
        args[#args + 1] = "--set"
        args[#args + 1] = "TearFree"
        args[#args + 1] = "on"
    end
    return args
end

local function run_xrandr(args, callback)
    local command = { "xrandr" }
    for _, arg in ipairs(args) do
        command[#command + 1] = arg
    end

    awful.spawn.easy_async(command, function(stdout)
        if callback then callback(stdout or "") end
    end)
end

local function refresh_tearfree(callback)
    if busy then
        gears.timer.start_new(RESTORE_DELAY, function()
            refresh_tearfree(callback)
        end)
        return
    end
    busy = true

    run_xrandr({ "--props" }, function(stdout)
        local outputs = parse_outputs(stdout)
        local args = tearfree_args(outputs)

        if #args == 0 then
            busy = false
            callback()
            return
        end

        run_xrandr(args, function()
            busy = false
            callback()
        end)
    end)
end

local function apply_layout(outputs)
    local args = {}
    local anchor = nil

    for _, output in ipairs(outputs) do
        args[#args + 1] = "--output"
        args[#args + 1] = output.name
        args[#args + 1] = "--auto"

        if not anchor then
            if not outputs[1].primary then
                args[#args + 1] = "--primary"
            end
            anchor = output.name
        else
            args[#args + 1] = "--right-of"
            args[#args + 1] = anchor
        end
    end

    for _, arg in ipairs(tearfree_args(outputs)) do
        args[#args + 1] = arg
    end

    run_xrandr(args, function()
        busy = false
    end)
end

-- X does not re-enable outputs after DPMS/reconnect. Poll cached RandR state
-- and restore any connected output that is disabled or mirrored.
local function check()
    if busy then return end
    busy = true

    -- --current reads cached RandR state and avoids EDID reads.
    run_xrandr({ "--current" }, function(stdout)
        local outputs = parse_outputs(stdout)

        if not needs_layout(outputs) then
            busy = false
            return
        end

        -- Skip layout work while every output is powered down.
        display_asleep(function(asleep)
            if asleep then
                busy = false
            else
                apply_layout(outputs)
            end
        end)
    end)
end

refresh_tearfree(function()
    gears.timer.start_new(RESTORE_DELAY, check)
end)

for _, signal_name in ipairs({ "added", "removed" }) do
    screen.connect_signal(signal_name, function()
        gears.timer.start_new(RESTORE_DELAY, function()
            refresh_tearfree(check)
        end)
    end)
end

gears.timer({
    timeout = POLL_INTERVAL,
    autostart = true,
    callback = check,
})
