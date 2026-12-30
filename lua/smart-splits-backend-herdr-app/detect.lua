local transport = require "smart-splits-backend-herdr-app.transport"

---@class Detect
local M = {}

---Check whether the herdr-app backend is available.
---@return boolean
function M.detect()
    return transport.caller ~= nil
        and vim.fn.executable "herdr-app" == 1
        and vim.fn.executable "hc" == 1
end

return M
