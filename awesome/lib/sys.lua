local sys = {}

function sys.read(path)
    local file = io.open(path, "r")
    if not file then return nil end

    local data = file:read("*a")
    file:close()
    return data
end

function sys.number(path)
    local data = sys.read(path)
    if not data then return nil end
    return tonumber(data:match("^%s*(%-?%d+)"))
end

return sys
