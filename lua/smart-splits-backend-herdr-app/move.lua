local herdr_app = require "smart-splits-backend-herdr-app.herdr-app"

---@class Move
local M = {}

---Move focus in the given direction.
---@param direction string Direction to move (e.g. `"up"`, `"down"`, `"left"`, `"right"`).
---@return boolean
function M.move(direction)
    local before = herdr_app.status()
    if
        not before
        or before.focused_pane ~= select(2, herdr_app.current_tab())
    then
        return false
    end

    local ok, _ = herdr_app.command("pane.go", { direction = direction })
    if not ok then
        return false
    end

    local after = herdr_app.status()
    return after ~= nil and after.focused_pane ~= before.focused_pane
end

return M
