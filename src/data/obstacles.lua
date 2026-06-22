-- src/data/obstacles.lua - obstacle type definitions
local assets = require("src.data.assets")
local game = require("src.data.game")

local M = { types = {} }

for i = 1, 6 do
  local key = "box" .. i
  local asset = assets[key]
  M.types[key] = {
    width = asset.width * game.obstacle_scale,
    height = asset.height * game.obstacle_scale,
    asset = asset,
  }
end

M.types.bird = {
  width = assets.bird1.width * game.obstacle_scale,
  height = assets.bird1.height * game.obstacle_scale,
  airborne = true,
  min_height = 120,
  max_height = 260,
  frames = { "bird1", "bird2", "bird3" },
  frame_time = 0.12,
  flip_x = true,
}

return M
