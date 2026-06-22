-- src/systems/score.lua - score tracking and display
local game = require("src.data.game")

local ScoreSystem = {}

function ScoreSystem.init()
  Game.score = 0
  print("ScoreSystem initialized")
end

function ScoreSystem.update(dt)
  if Game.player and Game.player.dead then
    return
  end

  Game.score = Game.score + game.score_per_second * dt
end

function ScoreSystem.draw()
  love.graphics.print(string.format("Score: %d", math.floor(Game.score)), 10, 10)
end

return ScoreSystem
