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
  if Game.state == "gameover" then
    love.graphics.printf("遊戲結束", 0, 200, 800, "center")
    love.graphics.printf("按 Enter / Space / 滑鼠左鍵 重新開始", 0, 240, 800, "center")
    love.graphics.printf("按 Esc 回到角色選單", 0, 275, 800, "center")
  end
end

return StateSystem
