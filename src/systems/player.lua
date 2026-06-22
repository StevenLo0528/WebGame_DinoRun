-- src/systems/player.lua - Player entity (physics, animation, draw) + system hooks
local game = require("src.data.game")
local player_data = require("src.data.player")
local StateSystem = require("src.systems.state")
local AudioSystem = require("src.systems.audio")

local PlayerSystem = {}

Player = {}
Player.__index = Player

function Player.new(x, y)
  local self = setmetatable({}, Player)
  self.x = x
  self.y = y
  self.vy = 0
  self.on_ground = true
  self.dead = false
  self.death_finished = false
  self.character = player_data.default_character
  self.animation = "run"
  self.current_frame = 1
  self.frame_timer = 0
  return self
end

function Player:get_hitbox()
  return {
    x = self.x + game.hitbox_padding,
    y = self.y + game.hitbox_padding,
    width = game.player_width - game.hitbox_padding * 2,
    height = game.player_height - game.hitbox_padding * 2,
  }
end

function Player:jump()
  if self.dead then return end

  if self.on_ground then
    self.vy = game.jump_velocity
    self.on_ground = false
    self.animation = "jump"
    self.current_frame = 1
    self.frame_timer = 0
    AudioSystem.play("jump")
  end
end

function Player:die()
  if self.dead then return end

  self.dead = true
  self.animation = "death"
  self.current_frame = 1
  self.frame_timer = 0
  AudioSystem.play("hit")
end

function Player:update(dt)
  if not self.dead then
    self.vy = self.vy + game.gravity * dt
    self.y = self.y + self.vy * dt

    if self.y >= game.ground_y then
      self.y = game.ground_y
      self.vy = 0
      self.on_ground = true
      if self.animation == "jump" then
        self.animation = "run"
        self.current_frame = 1
        self.frame_timer = 0
      end
    end
  end

  local anim = player_data.characters[self.character][self.animation]
  if anim then
    self.frame_timer = self.frame_timer + dt
    if self.frame_timer >= anim.time then
      self.frame_timer = self.frame_timer - anim.time
      if self.current_frame < #anim.frames then
        self.current_frame = self.current_frame + 1
      elseif self.dead then
        self.death_finished = true
      else
        self.current_frame = 1
      end
    end
  end
end

function Player:draw()
  local sprite_key = self.character .. "_" .. self.animation
  local sprite = Game.sprites[sprite_key]

  if sprite then
    local anim = player_data.characters[self.character][self.animation]
    local frame_index = anim.frames[self.current_frame] - 1
    local quad = love.graphics.newQuad(
      frame_index * anim.frame_width, 0,
      anim.frame_width, anim.frame_height,
      sprite:getWidth(), sprite:getHeight()
    )
    local scale_x = game.player_width / anim.frame_width
    local scale_y = game.player_height / anim.frame_height
    love.graphics.draw(sprite, quad, self.x, self.y, 0, scale_x, scale_y)
  else
    love.graphics.setColor(0.2, 0.8, 1)
    love.graphics.rectangle(
      "fill",
      self.x + game.hitbox_padding,
      self.y + game.hitbox_padding,
      game.player_width - game.hitbox_padding * 2,
      game.player_height - game.hitbox_padding * 2
    )
    love.graphics.setColor(1, 1, 1)
  end
end

function PlayerSystem.init()
  print("PlayerSystem initialized")
end

function PlayerSystem.reset()
  Game.player = Player.new(100, game.ground_y)
end

function PlayerSystem.jump()
  if Game.player then
    Game.player:jump()
  end
end

function PlayerSystem.update(dt)
  if Game.player then
    Game.player:update(dt)
    if Game.player.death_finished and not Game.player.gameover_triggered then
      Game.player.gameover_triggered = true
      StateSystem.set("gameover")
      AudioSystem.stop_music()
    end
  end
end

return PlayerSystem
