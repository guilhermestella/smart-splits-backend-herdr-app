#!/usr/bin/env lua
--- Test runner for smart-splits-backend-herdr-app.
---
--- Usage:
---   nvim --headless -l spec/runner.lua
---
--- Requires mini.nvim on the runtimepath. The Makefile handles installing it.

-- Make mini.nvim and the plugin's own modules discoverable via package.path.
-- `nvim --headless -l` runs from the repository root, so relative paths work.
package.path = ".test-deps/mini.nvim/lua/?.lua;" .. package.path
package.path = "lua/?.lua;" .. package.path
package.path = "spec/?.lua;" .. package.path

local MiniTest = require "mini.test"

-- Collect all spec files under spec/smart-splits-backend-herdr-app/.
local spec_dir = "spec/smart-splits-backend-herdr-app"
local spec_files = vim.fn.glob(spec_dir .. "/*_spec.lua", false, true)

local result = MiniTest.run {
    collect = {
        find_files = function()
            return spec_files
        end,
    },
    execute = {
        reporter = MiniTest.gen_reporter.stdout(),
    },
}

-- Exit with non-zero status if any tests failed.
if result and not result.all_success then
    os.exit(1)
end
