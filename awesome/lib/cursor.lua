local cursor = {}

function cursor.hand(widget)
    local old_cursor, old_wibox

    widget:connect_signal("mouse::enter", function()
        local wb = mouse.current_wibox
        if not wb then return end

        old_cursor, old_wibox = wb.cursor, wb
        wb.cursor = "hand2"
    end)

    widget:connect_signal("mouse::leave", function()
        if old_wibox then
            old_wibox.cursor = old_cursor
            old_wibox = nil
        end
    end)
end

return cursor
