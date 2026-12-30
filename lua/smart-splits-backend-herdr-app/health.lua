local detect = require "smart-splits-backend-herdr-app.detect"
local herdr_app = require "smart-splits-backend-herdr-app.herdr-app"

---@class HealthResult
---@field healthy boolean
---@field problems string[]

---@class Health
local M = {}

---Run health checks against the herdr-app backend.
---@return HealthResult
function M.health()
    local problems = {}

    if not detect.detect() then
        table.insert(problems, "backend environment not ready")
    end

    local ok = herdr_app.status()
    if not ok then
        table.insert(problems, "could not reach herdr-app (status failed)")
    end

    return {
        healthy = #problems == 0,
        problems = problems,
    }
end

function M.check()
    vim.health.start "smart-splits-backend-herdr-app"
    local result = M.health()
    if result.healthy then
        vim.health.ok "backend is healthy"
    else
        for _, problem in ipairs(result.problems) do
            vim.health.error(problem)
        end
    end
end

return M
