-- src/systems/render.lua - all drawing; no gameplay mutation here
local game = require("src.data.game")
local player_data = require("src.data.player")
local obstacles_data = require("src.data.obstacles")
local grass_data = require("src.data.grass")
local ObstacleSystem = require("src.systems.obstacles")

local RenderSystem = {}

function RenderSystem.init()
  if Game.fonts and Game.fonts.ui then
    love.graphics.setFont(Game.fonts.ui)
  else
    love.graphics.setFont(love.graphics.newFont(game.font_size))
  end
  print("RenderSystem initialized")
end

function RenderSystem.load_assets()
  local assets = require("src.data.assets")

  print("Loading assets...")

  for char_name, char_data in pairs(player_data.characters) do
    for anim_name, anim in pairs(char_data) do
      local sprite_key = char_name .. "_" .. anim_name
      local asset = assets[sprite_key]

      if asset then
        local ok, img = pcall(love.graphics.newImage, asset.path)
        if ok then
          Game.sprites[sprite_key] = img

          -- Measure the real frame size from the loaded sheet instead of
          -- assuming 32x32: each sheet is a horizontal strip of frame_count
          -- equal-width frames, so frame_width = sheet width / frame_count.
          anim.frame_width = img:getWidth() / anim.frame_count
          anim.frame_height = img:getHeight()

          local quads = {}
          for i = 1, anim.frame_count do
            quads[i] = love.graphics.newQuad(
              (i - 1) * anim.frame_width, 0,
              anim.frame_width, anim.frame_height,
              img:getWidth(), img:getHeight()
            )
          end
          Game.quads[sprite_key] = quads

          print("Loaded:", sprite_key, "from", asset.path,
            string.format("(%dx%d frame)", anim.frame_width, anim.frame_height))
        else
          print("Failed to load:", sprite_key, "from", asset.path)
        end
      end
    end
  end

  for type_name, type_data in pairs(obstacles_data.types) do
    if type_data.asset then
      local ok, img = pcall(love.graphics.newImage, type_data.asset.path)
      if ok then
        Game.sprites[type_name] = img
        print("Loaded:", type_name, "from", type_data.asset.path)
      else
        print("Failed to load:", type_name, "from", type_data.asset.path)
      end
    elseif type_data.frames then
      for _, frame_key in ipairs(type_data.frames) do
        local asset = assets[frame_key]
        local ok, img = pcall(love.graphics.newImage, asset.path)
        if ok then
          Game.sprites[frame_key] = img
          print("Loaded:", frame_key, "from", asset.path)
        else
          print("Failed to load:", frame_key, "from", asset.path)
        end
      end
    end
  end

  for _, key in ipairs({ "ground_tile_top", "ground_tile_fill" }) do
    local ground_asset = assets[key]
    local ok, img = pcall(love.graphics.newImage, ground_asset.path)
    if ok then
      Game.sprites[key] = img
      print("Loaded:", key, "from", ground_asset.path)
    else
      print("Failed to load:", key, "from", ground_asset.path)
    end
  end

  local bg_asset = assets.swamp_background
  local bg_ok, bg_img = pcall(love.graphics.newImage, bg_asset.path)
  if bg_ok then
    Game.sprites.background = bg_img
    print("Loaded:", "background", "from", bg_asset.path)
  else
    print("Failed to load:", "background", "from", bg_asset.path)
  end

  for _, tuft in ipairs(grass_data.tufts) do
    local grass_asset = assets[tuft.type]
    if grass_asset and not Game.sprites[tuft.type] then
      local g_ok, g_img = pcall(love.graphics.newImage, grass_asset.path)
      if g_ok then
        Game.sprites[tuft.type] = g_img
        print("Loaded:", tuft.type, "from", grass_asset.path)
      else
        print("Failed to load:", tuft.type, "from", grass_asset.path)
      end
    end
  end

  Game.fonts = Game.fonts or {}
  local font_ok, font = pcall(love.graphics.newFont, assets.ui_font.path, game.font_size)
  if font_ok then
    Game.fonts.ui = font
    print("Loaded:", "ui_font", "from", assets.ui_font.path)
  else
    print("Failed to load:", "ui_font", "from", assets.ui_font.path)
  end

  print("Asset loading complete.")
end

local function draw_background()
  local bg = Game.sprites.background
  if not bg then
    return
  end
  love.graphics.draw(bg, 0, 0, 0, 800 / bg:getWidth(), 600 / bg:getHeight())
end

local function draw_ground(ground_line)
  local top_tile = Game.sprites.ground_tile_top
  local fill_tile = Game.sprites.ground_tile_fill

  if not top_tile and not fill_tile then
    love.graphics.setColor(0.4, 0.26, 0.13)
    love.graphics.rectangle("fill", 0, ground_line, 800, 600 - ground_line)
    love.graphics.setColor(1, 1, 1)
    return
  end

  local reference_tile = top_tile or fill_tile
  local tile_w, tile_h = reference_tile:getWidth(), reference_tile:getHeight()
  local scroll_offset = Game.ground_scroll % tile_w

  local row = 0
  for y = ground_line, 600 - 1, tile_h do
    local tile = (row == 0 and top_tile) or fill_tile or top_tile
    for x = -tile_w - scroll_offset, 800 - 1, tile_w do
      love.graphics.draw(tile, x, y)
    end
    row = row + 1
  end
end

local function draw_grass(ground_line)
  local period = grass_data.period
  local scroll_offset = Game.ground_scroll % period

  for offset = -period, 800, period do
    for _, tuft in ipairs(grass_data.tufts) do
      local sprite = Game.sprites[tuft.type]
      if sprite then
        local x = tuft.x + offset - scroll_offset
        love.graphics.draw(sprite, x, ground_line - sprite:getHeight())
      end
    end
  end
end

function RenderSystem.draw()
  love.graphics.clear(0.53, 0.81, 0.92)

  draw_background()

  local ground_line = game.ground_y + game.player_height
  draw_ground(ground_line)
  draw_grass(ground_line)

  if Game.player then
    Game.player:draw()
  end

  ObstacleSystem.draw()
end

return RenderSystem
