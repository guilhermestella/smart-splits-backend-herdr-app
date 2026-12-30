local MiniTest = require "mini.test"
local mock = require "smart-splits-backend-herdr-app.mock"
local move = require "smart-splits-backend-herdr-app.move"

local T = MiniTest.new_set()

local function make_transport_sequence(results)
    local restore = mock.stub_system(results)
    mock.stub_caller "term-123"
    return restore
end

T["move.move.happy_path"] = function()
    -- status before, ls, command, status after → focus changed → true
    local restore = make_transport_sequence {
        {
            code = 0,
            stdout = vim.json.encode { focused_pane = "pane-1" },
            stderr = "",
        }, -- status before
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = {
                    {
                        tabs = {
                            {
                                terminals = {
                                    { terminal = "term-123", pane = "pane-1" },
                                },
                            },
                        },
                    },
                },
            },
            stderr = "",
        }, -- ls (current_tab)
        { code = 0, stdout = "", stderr = "" }, -- command → true
        {
            code = 0,
            stdout = vim.json.encode { focused_pane = "pane-2" },
            stderr = "",
        }, -- status after
    }
    MiniTest.expect.equality(move.move "up", true)
    restore()
end

T["move.move.status_before_nil"] = function()
    -- status before returns nil → false
    local restore = make_transport_sequence {
        { code = 1, stdout = "", stderr = "not running" }, -- status before fails
    }
    MiniTest.expect.equality(move.move "up", false)
    restore()
end

T["move.move.focused_pane_mismatch_before"] = function()
    -- focused_pane in status differs from current_tab pane → false
    local restore = make_transport_sequence {
        {
            code = 0,
            stdout = vim.json.encode { focused_pane = "pane-1" },
            stderr = "",
        }, -- status before
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = {
                    {
                        tabs = {
                            {
                                terminals = {
                                    { terminal = "term-123", pane = "pane-2" },
                                },
                            },
                        },
                    },
                },
            },
            stderr = "",
        }, -- ls → pane-2 != pane-1
    }
    MiniTest.expect.equality(move.move "up", false)
    restore()
end

T["move.move.command_fails"] = function()
    -- command returns false → false
    local restore = make_transport_sequence {
        {
            code = 0,
            stdout = vim.json.encode { focused_pane = "pane-1" },
            stderr = "",
        }, -- status before
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = {
                    {
                        tabs = {
                            {
                                terminals = {
                                    { terminal = "term-123", pane = "pane-1" },
                                },
                            },
                        },
                    },
                },
            },
            stderr = "",
        }, -- ls
        { code = 1, stdout = "", stderr = "command failed" }, -- command fails
    }
    MiniTest.expect.equality(move.move "up", false)
    restore()
end

T["move.move.status_after_nil"] = function()
    -- status after returns nil → false
    local restore = make_transport_sequence {
        {
            code = 0,
            stdout = vim.json.encode { focused_pane = "pane-1" },
            stderr = "",
        }, -- status before
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = {
                    {
                        tabs = {
                            {
                                terminals = {
                                    { terminal = "term-123", pane = "pane-1" },
                                },
                            },
                        },
                    },
                },
            },
            stderr = "",
        }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command ok
        { code = 1, stdout = "", stderr = "gone" }, -- status after fails
    }
    MiniTest.expect.equality(move.move "up", false)
    restore()
end

T["move.move.focus_unchanged"] = function()
    -- status after equals before → false
    local restore = make_transport_sequence {
        {
            code = 0,
            stdout = vim.json.encode { focused_pane = "pane-1" },
            stderr = "",
        }, -- status before
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = {
                    {
                        tabs = {
                            {
                                terminals = {
                                    { terminal = "term-123", pane = "pane-1" },
                                },
                            },
                        },
                    },
                },
            },
            stderr = "",
        }, -- ls
        { code = 0, stdout = "", stderr = "" }, -- command ok
        {
            code = 0,
            stdout = vim.json.encode { focused_pane = "pane-1" },
            stderr = "",
        }, -- status after → unchanged
    }
    MiniTest.expect.equality(move.move "up", false)
    restore()
end

return T
