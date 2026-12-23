local awful = require("awful")
local gears = require("gears")
local lgi = require("lgi")

local Playerctl = lgi.Playerctl
local player = nil

local function cover_path()
    local base = os.getenv("XDG_CACHE_HOME")
    if not base or base == "" then
        base = os.getenv("HOME") .. "/.cache"
    end
    return base .. "/awesome/cover.png"
end

local function emit_player(artist, title, status, image)
    awesome.emit_signal("evil::playerctl", {
        artist = artist or "",
        title = title or "",
        status = status or "",
        image = image or "",
    })
end

local update_metadata

update_metadata = function()
    if not player then return end

    local title = player:get_title()
    if not title then return end

    local artist = player:get_artist() or ""
    local status = player.playback_status

    awful.spawn.easy_async({ "playerctl", "metadata", "mpris:artUrl" }, function(stdout)
        local link = (stdout or ""):gsub("%s+$", "")
        link = link:gsub("open%.spotify%.com", "i.scdn.co")

        if link == "" then
            emit_player(artist, title, status, "")
            return
        end

        local path = cover_path()
        gears.filesystem.make_directories(path:match("^(.*)/[^/]+$") or ".")
        awful.spawn.easy_async({ "curl", "-s", link, "--output", path }, function(_, _, reason, code)
            emit_player(artist, title, status, (reason == "exit" and code == 0) and path or "")
        end)
    end)
end

local function exit_player()
    emit_player("", "", "STOPPED", "")
    player = nil
end

-- Poll only until a player appears; lgi emits updates while attached.
local function poll_player()
    if player then return end

    awful.spawn.easy_async({ "playerctl", "status" }, function(stdout)
        local out = (stdout or ""):gsub("[\r\n]", "")
        if out ~= "" and player == nil then
            player = Playerctl.Player{}
            player.on_metadata = update_metadata
            player.on_exit = exit_player
            update_metadata()
        end
    end)
end

gears.timer.delayed_call(poll_player)
gears.timer({
    timeout = 10,
    autostart = true,
    callback = poll_player,
})

awesome.connect_signal("evil::playerctl::previous", function()
    if not player then return end
    player:previous()
end)

awesome.connect_signal("evil::playerctl::next", function()
    if not player then return end
    player:next()
end)

awesome.connect_signal("evil::playerctl::play_pause", function()
    if not player then return end
    player:play_pause()
end)
