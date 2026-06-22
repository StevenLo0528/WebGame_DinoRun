-- conf.lua - LOVE2D Configuration
function love.conf(t)
  t.window.title = "LOVE2D Runner"
  t.window.width = 800
  t.window.height = 600
  t.modules.audio = true
  t.modules.joystick = false
end
