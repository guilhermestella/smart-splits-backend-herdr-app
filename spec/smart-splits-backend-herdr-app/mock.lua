--- Mock helpers for stubbing Neovim APIs used by the plugin.
--- All functions return a `restore` callable to revert the stub.

local M = {}

---Store originals so they can be restored.
local orig_system = vim.system
local orig_executable = vim.fn.executable
local transport = require "smart-splits-backend-herdr-app.transport"
local orig_caller = transport.caller

---Stub `vim.system` to return canned results without running real commands.
---@param results table[]|nil List of `{code, stdout, stderr}` results, consumed in order.
---@return fun() restore Restore original `vim.system`.
function M.stub_system(results)
    results = results or {}
    local idx = 0
    vim.system = function(args, opts)
        idx = idx + 1
        local result = results[idx]
            or results[#results]
            or { code = 0, stdout = "", stderr = "" }
        return {
            wait = function()
                return result
            end,
        }
    end
    return function()
        vim.system = orig_system
    end
end

---Stub `vim.system` while capturing the arguments passed to each call.
---@param results table[]|nil List of `{code, stdout, stderr}` results, consumed in order.
---@return table calls Captured `{args, opts}` for each call, in order.
---@return fun() restore Restore original `vim.system`.
function M.stub_system_capture(results)
    results = results or {}
    local calls = {}
    local idx = 0
    vim.system = function(args, opts)
        idx = idx + 1
        table.insert(calls, { args = args, opts = opts })
        local result = results[idx]
            or results[#results]
            or { code = 0, stdout = "", stderr = "" }
        return {
            wait = function()
                return result
            end,
        }
    end
    return calls, function()
        vim.system = orig_system
    end
end

---Stub `vim.fn.executable` to return canned values per binary name.
---@param map table<string, integer> Binary name → 1 (found) or 0 (not found).
---@return fun() restore Restore original `vim.fn.executable`.
function M.stub_executable(map)
    map = map or {}
    vim.fn.executable = function(bin)
        return map[bin] or 0
    end
    return function()
        vim.fn.executable = orig_executable
    end
end

---Stub `vim.env.HC_TERMINAL_ID`.
---@param value string|nil
---@return fun() restore Restore original env value.
function M.stub_terminal_id(value)
    local orig = vim.env.HC_TERMINAL_ID
    if value == nil then
        vim.env.HC_TERMINAL_ID = nil
    else
        vim.env.HC_TERMINAL_ID = value
    end
    return function()
        vim.env.HC_TERMINAL_ID = orig
    end
end

---Stub `transport.caller` (the resolved HC_TERMINAL_ID captured at module load).
---This is the value actually read by `herdr-app.current_tab()` and `detect.detect()`.
---@param value string|nil
---@return fun() restore Restore original `transport.caller`.
function M.stub_caller(value)
    transport.caller = value
    return function()
        transport.caller = orig_caller
    end
end

return M
