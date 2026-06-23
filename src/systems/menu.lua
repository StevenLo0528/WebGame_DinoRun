-- src/systems/menu.lua - start-screen character select menu
local game = require("src.data.game")
local player_data = require("src.data.player")

local MenuSystem = {}

local SWITCH_COOLDOWN = 0.2

function MenuSystem.init()
  MenuSystem.index = 1
  local current = Game.selected_character or player_data.default_character
  for i, name in ipairs(player_data.order) do
    if name == current then
      MenuSystem.index = i
    end
  end
  MenuSystem.cooldown_timer = 0
  MenuSystem.preview_frame = 1
  MenuSystem.preview_timer = 0
  print("MenuSystem initialized")
end

function MenuSystem.current_character()
  return player_data.order[MenuSystem.index]
end

function MenuSystem.move(direction)
  if MenuSystem.cooldown_timer > 0 then
    return
  end

  local count = #player_data.order
  MenuSystem.index = ((MenuSystem.index - 1 + direction) % count) + 1
  MenuSystem.cooldown_timer = SWITCH_COOLDOWN
  MenuSystem.preview_frame = 1
  MenuSystem.preview_timer = 0
end

function MenuSystem.confirm()
  Game.selected_character = MenuSystem.current_character()
end

function MenuSystem.update(dt)
  if MenuSystem.cooldown_timer > 0 then
    MenuSystem.cooldown_timer = MenuSystem.cooldown_timer - dt
  end

  local anim = player_data.characters[MenuSystem.current_character()].idle
  if anim and anim.time then
    MenuSystem.preview_timer = MenuSystem.preview_timer + dt
    if MenuSystem.preview_timer >= anim.time then
      MenuSystem.preview_timer = MenuSystem.preview_timer - anim.time
      MenuSystem.preview_frame = MenuSystem.preview_frame % #anim.frames + 1
    end
  end
end

function MenuSystem.draw()
  local char_name = MenuSystem.current_character()
  local anim = player_data.characters[char_name].idle
  local sprite_key = char_name .. "_idle"
  local sprite = Game.sprites[sprite_key]
  local quads = Game.quads[sprite_key]

  love.graphics.printf("選擇角色", 0, 120, 800, "center")
  love.graphics.printf("< " .. player_data.display_names[char_name] .. " >", 0, 170, 800, "center")

  if sprite and quads and anim then
    local quad = quads[anim.frames[MenuSystem.preview_frame]]
    local scale_x = game.player_width / anim.frame_width
    local scale_y = game.player_height / anim.frame_height
    local draw_x = 400 - (anim.frame_width * scale_x) / 2
    local draw_y = 280
    love.graphics.draw(sprite, quad, draw_x, draw_y, 0, scale_x, scale_y)
  end

  love.graphics.printf("左右方向鍵切換角色", 0, 420, 800, "center")
  love.graphics.printf("Enter / Space / 滑鼠左鍵 確認", 0, 460, 800, "center")
end

return MenuSystem
