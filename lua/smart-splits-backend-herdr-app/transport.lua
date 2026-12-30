---@class Transport
---@field caller string|nil
local M = { caller = vim.env.HC_TERMINAL_ID }

---Run a command via vim.system and parse the result.
---@param args string[] Command and arguments to execute.
---@return any|boolean|nil result Decoded JSON value, `true` on empty stdout, or `nil` on failure.
---@return string|nil err Error message, if any.
function M.call(args)
    local result = vim.system(args, { text = true, timeout = 5000 }):wait()
    if result.code ~= 0 then
        return nil, vim.trim(result.stderr or "")
    end

    if result.stdout == "" then
        return true
    end

    local ok, value = pcall(vim.json.decode, result.stdout)
    if ok then
        return value
    end

    return nil, result.stdout
end

return M
