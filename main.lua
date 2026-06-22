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

Game = {
  state = "start",
  score = 0,
  distance = 0,
  player = nil,
  obstacles = {},
  sprites = {},
  animations = {},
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
end

function love.update(dt)
  StateSystem.update(dt)
  if Game.state == "playing" then
    PlayerSystem.update(dt)
    WorldSystem.update(dt)
    ObstacleSystem.update(dt)
    ScoreSystem.update(dt)
  end
end

function love.draw()
  RenderSystem.draw()
  ScoreSystem.draw()
  StateSystem.draw()
end

local function primary_action()
  if Game.state == "playing" then
    PlayerSystem.jump()
  elseif Game.state == "start" or Game.state == "gameover" then
    StateSystem.set("playing")
    ScoreSystem.init()
    WorldSystem.init()
    ObstacleSystem.init()
    PlayerSystem.reset()
    AudioSystem.play("start")
    AudioSystem.play_music()
  end
end

function love.keypressed(key)
  InputSystem.handle_keypressed(key)
  if key == "space" or key == "up" then
    primary_action()
  end
end

function love.mousepressed(x, y, button)
  if button == 1 then
    primary_action()
  end
end
