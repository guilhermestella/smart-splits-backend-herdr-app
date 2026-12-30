local MiniTest = require "mini.test"
local mock = require "smart-splits-backend-herdr-app.mock"
local transport = require "smart-splits-backend-herdr-app.transport"

local T = MiniTest.new_set()

T["transport.call"] = function()
    -- success with JSON object output
    local restore = mock.stub_system {
        { code = 0, stdout = '{"ok": true}', stderr = "" },
    }
    local result, err = transport.call { "herdr-app", "status" }
    MiniTest.expect.equality(err, nil)
    MiniTest.expect.equality(result, { ok = true })
    restore()

    -- success with empty stdout returns true
    restore = mock.stub_system {
        { code = 0, stdout = "", stderr = "" },
    }
    result, err = transport.call { "herdr-app", "status" }
    MiniTest.expect.equality(err, nil)
    MiniTest.expect.equality(result, true)
    restore()

    -- non-zero exit code returns nil and stderr
    restore = mock.stub_system {
        { code = 1, stdout = "", stderr = "command not found" },
    }
    result, err = transport.call { "herdr-app", "status" }
    MiniTest.expect.equality(result, nil)
    MiniTest.expect.equality(err, "command not found")
    restore()

    -- invalid JSON returns nil and raw stdout
    restore = mock.stub_system {
        { code = 0, stdout = "not json", stderr = "" },
    }
    result, err = transport.call { "herdr-app", "status" }
    MiniTest.expect.equality(result, nil)
    MiniTest.expect.equality(err, "not json")
    restore()

    -- consumes results in order; falls back to last result when exhausted
    restore = mock.stub_system {
        { code = 0, stdout = '{"n": 1}', stderr = "" },
        { code = 0, stdout = '{"n": 2}', stderr = "" },
    }
    local r1 = transport.call { "a" }
    local r2 = transport.call { "b" }
    local r3 = transport.call { "c" }
    MiniTest.expect.equality(r1, { n = 1 })
    MiniTest.expect.equality(r2, { n = 2 })
    MiniTest.expect.equality(r3, { n = 2 })
    restore()
end

return T
