-- src/systems/obstacles.lua - obstacle spawning, scrolling, collision
local game = require("src.data.game")
local obstacles_data = require("src.data.obstacles")
local WorldSystem = require("src.systems.world")

local ObstacleSystem = {}

ObstacleSystem.obstacles = {}
ObstacleSystem.spawn_timer = 0
ObstacleSystem.next_spawn_time = 0

local function random_type()
  local keys = {}
  for k in pairs(obstacles_data.types) do
    keys[#keys + 1] = k
  end
  return keys[love.math.random(1, #keys)]
end

local function random_interval()
  return love.math.random() * (game.obstacle_max_interval - game.obstacle_min_interval) + game.obstacle_min_interval
end

function ObstacleSystem.init()
  ObstacleSystem.obstacles = {}
  ObstacleSystem.spawn_timer = 0
  ObstacleSystem.next_spawn_time = random_interval()
  print("ObstacleSystem initialized")
end

function ObstacleSystem.spawn()
  local type_name = random_type()
  local type_data = obstacles_data.types[type_name]

  local ground_line = game.ground_y + game.player_height
  local y
  if type_data.airborne then
    local clearance = love.math.random(type_data.min_height, type_data.max_height)
    y = ground_line - clearance
  else
    y = ground_line - type_data.height
  end

  table.insert(ObstacleSystem.obstacles, {
    type = type_name,
    x = 800,
    y = y,
    width = type_data.width,
    height = type_data.height,
    frames = type_data.frames,
    frame_time = type_data.frame_time,
    frame_index = 1,
    frame_timer = 0,
    flip_x = type_data.flip_x,
  })
end

function ObstacleSystem.update(dt)
  if Game.player and Game.player.dead then
    return
  end

  ObstacleSystem.spawn_timer = ObstacleSystem.spawn_timer + dt
  if ObstacleSystem.spawn_timer >= ObstacleSystem.next_spawn_time then
    ObstacleSystem.spawn_timer = 0
    ObstacleSystem.next_spawn_time = random_interval()
    ObstacleSystem.spawn()
  end

  local speed = WorldSystem.get_speed()
  for i = #ObstacleSystem.obstacles, 1, -1 do
    local obstacle = ObstacleSystem.obstacles[i]
    obstacle.x = obstacle.x - speed * dt

    if obstacle.frames then
      obstacle.frame_timer = obstacle.frame_timer + dt
      if obstacle.frame_timer >= obstacle.frame_time then
        obstacle.frame_timer = obstacle.frame_timer - obstacle.frame_time
        obstacle.frame_index = obstacle.frame_index % #obstacle.frames + 1
      end
    end

    if obstacle.x + obstacle.width < 0 then
      table.remove(ObstacleSystem.obstacles, i)
    end
  end

  if Game.player and not Game.player.dead and ObstacleSystem.check_collision(Game.player) then
    Game.player:die()
  end
end

function ObstacleSystem.check_collision(player)
  local player_hitbox = player:get_hitbox()

  for i = #ObstacleSystem.obstacles, 1, -1 do
    local obstacle = ObstacleSystem.obstacles[i]
    if ObstacleSystem.collides(player_hitbox, obstacle) then
      print("Collision hit!", obstacle.type)
      return true
    end
  end

  return false
end

function ObstacleSystem.collides(a, b)
  return a.x < b.x + b.width and
         a.x + a.width > b.x and
         a.y < b.y + b.height and
         a.y + a.height > b.y
end

function ObstacleSystem.draw()
  for _, obstacle in ipairs(ObstacleSystem.obstacles) do
    local sprite_key = obstacle.frames and obstacle.frames[obstacle.frame_index] or obstacle.type
    local sprite = Game.sprites[sprite_key]
    if sprite then
      local scale_x = obstacle.width / sprite:getWidth()
      local scale_y = obstacle.height / sprite:getHeight()
      if obstacle.flip_x then
        love.graphics.draw(sprite, obstacle.x + obstacle.width, obstacle.y, 0, -scale_x, scale_y)
      else
        love.graphics.draw(sprite, obstacle.x, obstacle.y, 0, scale_x, scale_y)
      end
    else
      love.graphics.setColor(0.6, 0.3, 0.1)
      love.graphics.rectangle("fill", obstacle.x, obstacle.y, obstacle.width, obstacle.height)
      love.graphics.setColor(1, 1, 1)
    end
  end
end

return ObstacleSystem
