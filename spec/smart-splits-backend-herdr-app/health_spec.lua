local MiniTest = require "mini.test"
local mock = require "smart-splits-backend-herdr-app.mock"
local detect = require "smart-splits-backend-herdr-app.detect"
local herdr_app = require "smart-splits-backend-herdr-app.herdr-app"
local health = require "smart-splits-backend-herdr-app.health"

local T = MiniTest.new_set()

local function stub_modules(detect_result, status_result)
    local orig_detect = detect.detect
    local orig_status = herdr_app.status
    detect.detect = function()
        return detect_result
    end
    herdr_app.status = function()
        return status_result
    end
    return function()
        detect.detect = orig_detect
        herdr_app.status = orig_status
    end
end

T["health.health.healthy"] = function()
    local restore = stub_modules(true, { focused_pane = "pane-1" })
    local result = health.health()
    MiniTest.expect.equality(result.healthy, true)
    MiniTest.expect.equality(#result.problems, 0)
    restore()
end

T["health.health.detect_fails"] = function()
    local restore = stub_modules(false, { focused_pane = "pane-1" })
    local result = health.health()
    MiniTest.expect.equality(result.healthy, false)
    MiniTest.expect.equality(
        result.problems,
        { "backend environment not ready" }
    )
    restore()
end

T["health.health.status_fails"] = function()
    local restore = stub_modules(true, nil)
    local result = health.health()
    MiniTest.expect.equality(result.healthy, false)
    MiniTest.expect.equality(
        result.problems,
        { "could not reach herdr-app (status failed)" }
    )
    restore()
end

T["health.health.both_fail"] = function()
    local restore = stub_modules(false, nil)
    local result = health.health()
    MiniTest.expect.equality(result.healthy, false)
    MiniTest.expect.equality(result.problems, {
        "backend environment not ready",
        "could not reach herdr-app (status failed)",
    })
    restore()
end

return T
