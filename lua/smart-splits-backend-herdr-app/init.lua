local detect = require "smart-splits-backend-herdr-app.detect"
local move = require "smart-splits-backend-herdr-app.move"
local resize = require "smart-splits-backend-herdr-app.resize"
local health = require "smart-splits-backend-herdr-app.health"

---@class SmartSplitsBackendHerdrApp
---@field name string
---@field protocol_version string
---@field detect fun(): boolean
---@field move fun(direction: string): boolean
---@field resize fun(direction: string, opts: table|nil): boolean
---@field health fun(): table
local M = {
    name = "smart-splits-backend-herdr-app",
    protocol_version = "3.0.0",
    detect = detect.detect,
    move = move.move,
    resize = resize.resize,
    health = health.health,
}

return M
