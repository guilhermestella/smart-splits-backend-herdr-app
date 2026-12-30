local transport = require "smart-splits-backend-herdr-app.transport"

---@class HerdrApp
local M = {}

---Send a command to herdr-app via `herdr-app do <name> <json>`.
---@param name string Command name (e.g. `"pane.go"`).
---@param args table Arguments table, JSON-encoded.
---@return any|boolean|nil result
---@return string|nil err
function M.command(name, args)
    return transport.call { "herdr-app", "do", name, vim.json.encode(args) }
end

---Fetch the current status from herdr-app.
---@return any|boolean|nil result
---@return string|nil err
function M.status()
    return transport.call { "herdr-app", "status" }
end

---Resolve the tab and pane for the current terminal (HC_TERMINAL_ID).
---@return table|nil tab
---@return string|nil pane
function M.current_tab()
    local layout = transport.call { "herdr-app", "ls" }
    for _, space in ipairs(layout and layout.spaces or {}) do
        for _, tab in ipairs(space.tabs) do
            for _, item in ipairs(tab.terminals) do
                if item.terminal == transport.caller then
                    return tab, item.pane
                end
            end
        end
    end
end

return M
