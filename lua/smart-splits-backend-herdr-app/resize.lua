local herdr_app = require "smart-splits-backend-herdr-app.herdr-app"

---@class Resize
local M = {}

---Resize the focused pane in the given direction.
---@param direction string Direction to resize (e.g. `"up"`, `"down"`, `"left"`, `"right"`).
---@param opts table|nil Options, with optional `amount` field (default `3`).
---@return boolean
function M.resize(direction, opts)
    local _, pane = herdr_app.current_tab()
    if not pane then
        return false
    end

    local vertical = direction == "up" or direction == "down"
    local px = (opts and opts.amount or 3) * (vertical and 18 or 9)

    return herdr_app.command(
        "pane.resize",
        { pane = pane, direction = direction, px = px }
    ) ~= nil
end

return M
