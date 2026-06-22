-- src/systems/world.lua - world scrolling / distance tracking
local game = require("src.data.game")

local WorldSystem = {}

function WorldSystem.init()
  Game.distance = 0
  Game.ground_scroll = 0
  print("WorldSystem initialized")
end

function WorldSystem.get_speed()
  return game.player_speed + Game.score * game.speed_per_score
end

function WorldSystem.update(dt)
  if Game.player and Game.player.dead then
    return
  end

  local speed = WorldSystem.get_speed()
  Game.distance = Game.distance + speed * dt
  Game.ground_scroll = Game.ground_scroll + speed * dt
end

return WorldSystem
