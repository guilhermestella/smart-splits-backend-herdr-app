local MiniTest = require "mini.test"
local mock = require "smart-splits-backend-herdr-app.mock"
local detect = require "smart-splits-backend-herdr-app.detect"

local T = MiniTest.new_set()

T["detect.detect"] = function()
    -- all conditions met → true
    local restore_caller = mock.stub_caller "term-123"
    local restore_exec = mock.stub_executable {
        ["herdr-app"] = 1,
        ["hc"] = 1,
    }
    MiniTest.expect.equality(detect.detect(), true)
    restore_exec()
    restore_caller()

    -- missing HC_TERMINAL_ID → false
    restore_caller = mock.stub_caller(nil)
    restore_exec = mock.stub_executable {
        ["herdr-app"] = 1,
        ["hc"] = 1,
    }
    MiniTest.expect.equality(detect.detect(), false)
    restore_exec()
    restore_caller()

    -- herdr-app not executable → false
    restore_caller = mock.stub_caller "term-123"
    restore_exec = mock.stub_executable {
        ["herdr-app"] = 0,
        ["hc"] = 1,
    }
    MiniTest.expect.equality(detect.detect(), false)
    restore_exec()
    restore_caller()

    -- hc not executable → false
    restore_caller = mock.stub_caller "term-123"
    restore_exec = mock.stub_executable {
        ["herdr-app"] = 1,
        ["hc"] = 0,
    }
    MiniTest.expect.equality(detect.detect(), false)
    restore_exec()
    restore_caller()

    -- nothing available → false
    restore_caller = mock.stub_caller(nil)
    restore_exec = mock.stub_executable {}
    MiniTest.expect.equality(detect.detect(), false)
    restore_exec()
    restore_caller()
end

return T
