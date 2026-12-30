local MiniTest = require "mini.test"
local mock = require "smart-splits-backend-herdr-app.mock"
local resize = require "smart-splits-backend-herdr-app.resize"

local T = MiniTest.new_set()

local function layout_with_pane(pane)
    return vim.json.encode {
        spaces = {
            {
                tabs = {
                    {
                        terminals = {
                            { terminal = "term-123", pane = pane },
                        },
                    },
                },
            },
        },
    }
end

T["resize.resize.nil_pane"] = function()
    -- no matching terminal → false
    local restore = mock.stub_system {
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = { { tabs = { { terminals = {} } } } },
            },
            stderr = "",
        },
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize "up", false)
    restore()
end

T["resize.resize.up"] = function()
    -- up → vertical → px = amount * 18
    local restore = mock.stub_system {
        { code = 0, stdout = layout_with_pane "pane-1", stderr = "" }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command → true
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize "up", true)
    restore()
end

T["resize.resize.down"] = function()
    -- down → vertical → px = amount * 18
    local restore = mock.stub_system {
        { code = 0, stdout = layout_with_pane "pane-1", stderr = "" }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command → true
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize "down", true)
    restore()
end

T["resize.resize.left"] = function()
    -- left → horizontal → px = amount * 9
    local restore = mock.stub_system {
        { code = 0, stdout = layout_with_pane "pane-1", stderr = "" }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command → true
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize "left", true)
    restore()
end

T["resize.resize.right"] = function()
    -- right → horizontal → px = amount * 9
    local restore = mock.stub_system {
        { code = 0, stdout = layout_with_pane "pane-1", stderr = "" }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command → true
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize "right", true)
    restore()
end

T["resize.resize.default_amount"] = function()
    -- default amount is 3; up → px = 3 * 18 = 54
    local calls, restore = mock.stub_system_capture {
        { code = 0, stdout = layout_with_pane "pane-1", stderr = "" }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command → true
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize("up", nil), true)
    MiniTest.expect.equality(#calls, 2)
    local command_args = calls[2].args
    -- args: { "herdr-app", "do", "pane.resize", <json> }
    local payload = vim.json.decode(command_args[4])
    MiniTest.expect.equality(payload.pane, "pane-1")
    MiniTest.expect.equality(payload.direction, "up")
    MiniTest.expect.equality(payload.px, 54)
    restore()
end

T["resize.resize.custom_amount"] = function()
    -- custom amount 5; up → px = 5 * 18 = 90
    local calls, restore = mock.stub_system_capture {
        { code = 0, stdout = layout_with_pane "pane-1", stderr = "" }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command → true
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize("up", { amount = 5 }), true)
    local command_args = calls[2].args
    local payload = vim.json.decode(command_args[4])
    MiniTest.expect.equality(payload.px, 90)
    restore()
end

T["resize.resize.command_fails"] = function()
    -- command returns nil → false
    local restore = mock.stub_system {
        { code = 0, stdout = layout_with_pane "pane-1", stderr = "" }, -- ls
        { code = 1, stdout = "", stderr = "resize failed" }, -- command fails
    }
    mock.stub_caller "term-123"
    MiniTest.expect.equality(resize.resize "up", false)
    restore()
end

return T
