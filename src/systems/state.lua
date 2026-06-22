-- src/systems/state.lua - game state management (start / playing / gameover)
local StateSystem = {}

function StateSystem.init()
  Game.state = "start"
  print("State System initialized")
end

function StateSystem.set(new_state)
  Game.state = new_state
end

function StateSystem.update(dt)
end

function StateSystem.draw()
  if Game.state == "start" then
    love.graphics.printf("Press SPACE to start", 0, 240, 800, "center")
  elseif Game.state == "gameover" then
    love.graphics.printf("GAME OVER", 0, 200, 800, "center")
    love.graphics.printf("Press SPACE to restart", 0, 240, 800, "center")
  end
end

return StateSystem
