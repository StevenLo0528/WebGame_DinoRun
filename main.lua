-- main.lua - LOVE2D Runner Game Bootstrap
-- Bootstrap only: load systems and wire LOVE callbacks. No game logic here.

local StateSystem = require("src.systems.state")
local InputSystem = require("src.systems.input")
local PlayerSystem = require("src.systems.player")
local WorldSystem = require("src.systems.world")
local ObstacleSystem = require("src.systems.obstacles")
local RenderSystem = require("src.systems.render")
local ScoreSystem = require("src.systems.score")
local AudioSystem = require("src.systems.audio")
local MenuSystem = require("src.systems.menu")
local player_data = require("src.data.player")

Game = {
  state = "start",
  score = 0,
  distance = 0,
  player = nil,
  obstacles = {},
  sprites = {},
  quads = {},
  animations = {},
  selected_character = player_data.default_character,
}

function love.load()
  print("LOVE2D Runner - Loading...")

  RenderSystem.load_assets()
  AudioSystem.load_assets()

  StateSystem.init()
  InputSystem.init()
  PlayerSystem.init()
  WorldSystem.init()
  ObstacleSystem.init()
  RenderSystem.init()
  ScoreSystem.init()
  AudioSystem.init()
  MenuSystem.init()
end

function love.update(dt)
  StateSystem.update(dt)
  if Game.state == "start" then
    MenuSystem.update(dt)
  elseif Game.state == "playing" then
    PlayerSystem.update(dt)
    WorldSystem.update(dt)
    ObstacleSystem.update(dt)
    ScoreSystem.update(dt)
  end
end

function love.draw()
  RenderSystem.draw()
  ScoreSystem.draw()
  if Game.state == "start" then
    MenuSystem.draw()
  end
  StateSystem.draw()
end

local function start_game()
  StateSystem.set("playing")
  ScoreSystem.init()
  WorldSystem.init()
  ObstacleSystem.init()
  PlayerSystem.reset()
  AudioSystem.play("start")
  AudioSystem.play_music()
end

local function go_to_menu()
  StateSystem.set("start")
  MenuSystem.init()
end

local function primary_action()
  if Game.state == "playing" then
    PlayerSystem.jump()
  elseif Game.state == "start" then
    MenuSystem.confirm()
    start_game()
  elseif Game.state == "gameover" then
    start_game()
  end
end

function love.keypressed(key)
  InputSystem.handle_keypressed(key)

  if Game.state == "start" and (key == "left" or key == "right") then
    MenuSystem.move(key == "left" and -1 or 1)
    return
  end

  if Game.state == "gameover" and key == "escape" then
    go_to_menu()
    return
  end

  if key == "space" or key == "up" or key == "return" then
    primary_action()
  end
end

function love.mousepressed(x, y, button)
  if button == 1 then
    primary_action()
  end
end
