local MiniTest = require "mini.test"
local mock = require "smart-splits-backend-herdr-app.mock"
local herdr_app = require "smart-splits-backend-herdr-app.herdr-app"

local T = MiniTest.new_set()

T["herdr-app.command"] = function()
    -- delegates to transport with correct args
    local restore = mock.stub_system {
        { code = 0, stdout = '{"ok": true}', stderr = "" },
    }
    local result, err = herdr_app.command("pane.go", { direction = "up" })
    MiniTest.expect.equality(err, nil)
    MiniTest.expect.equality(result, { ok = true })
    restore()
end

T["herdr-app.status"] = function()
    -- delegates to transport with status args
    local restore = mock.stub_system {
        { code = 0, stdout = '{"focused_pane": "pane-1"}', stderr = "" },
    }
    local result = herdr_app.status()
    MiniTest.expect.equality(result.focused_pane, "pane-1")
    restore()
end

T["herdr-app.current_tab"] = function()
    -- finds matching terminal in layout
    local restore = mock.stub_system {
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = {
                    {
                        tabs = {
                            {
                                terminals = {
                                    { terminal = "other", pane = "pane-other" },
                                    {
                                        terminal = "term-123",
                                        pane = "pane-target",
                                    },
                                },
                            },
                        },
                    },
                },
            },
            stderr = "",
        },
    }
    mock.stub_caller "term-123"
    local tab, pane = herdr_app.current_tab()
    MiniTest.expect.equality(pane, "pane-target")
    MiniTest.expect.equality(tab.terminals[2].terminal, "term-123")
    restore()
end

T["herdr-app.current_tab.no_match"] = function()
    -- returns nil when terminal not found
    local restore = mock.stub_system {
        {
            code = 0,
            stdout = vim.json.encode {
                spaces = {
                    {
                        tabs = {
                            {
                                terminals = {
                                    { terminal = "other", pane = "pane-other" },
                                },
                            },
                        },
                    },
                },
            },
            stderr = "",
        },
    }
    mock.stub_caller "term-missing"
    local tab, pane = herdr_app.current_tab()
    MiniTest.expect.equality(tab, nil)
    MiniTest.expect.equality(pane, nil)
    restore()
end

T["herdr-app.current_tab.empty_layout"] = function()
    -- returns nil when layout is empty / nil
    local restore = mock.stub_system {
        { code = 0, stdout = '{"spaces": []}', stderr = "" },
    }
    mock.stub_caller "term-123"
    local tab, pane = herdr_app.current_tab()
    MiniTest.expect.equality(tab, nil)
    MiniTest.expect.equality(pane, nil)
    restore()
end

return T
