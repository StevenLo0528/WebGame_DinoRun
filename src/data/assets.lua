-- src/data/assets.lua
-- Asset name -> file path / frame info mapping.
-- Frame sizes were verified with image:getWidth()/getHeight(), not assumed:
-- Pink_Monster_Idle_4.png = 128x32 -> 4 frames of 32x32; same 32x32 frame size
-- holds across Pink/Owlet/Dude monster animation sheets.

local heroes = { "Pink_Monster", "Owlet_Monster", "Dude_Monster" }
local hero_dirs = {
  Pink_Monster = "1 Pink_Monster",
  Owlet_Monster = "2 Owlet_Monster",
  Dude_Monster = "3 Dude_Monster",
}

-- animation name -> (suffix in filename, frame count, frame time)
local hero_animations = {
  idle = { suffix = "Idle_4", frames = 4, time = 0.2 },
  run = { suffix = "Run_6", frames = 6, time = 0.1 },
  walk = { suffix = "Walk_6", frames = 6, time = 0.12 },
  jump = { suffix = "Jump_8", frames = 8, time = 0.1 },
  climb = { suffix = "Climb_4", frames = 4, time = 0.15 },
  hurt = { suffix = "Hurt_4", frames = 4, time = 0.15 },
  death = { suffix = "Death_8", frames = 8, time = 0.12 },
  attack1 = { suffix = "Attack1_4", frames = 4, time = 0.1 },
  attack2 = { suffix = "Attack2_6", frames = 6, time = 0.1 },
  push = { suffix = "Push_6", frames = 6, time = 0.12 },
  throw = { suffix = "Throw_4", frames = 4, time = 0.1 },
}

local M = {}

for _, hero in ipairs(heroes) do
  local dir = hero_dirs[hero]
  for anim_name, info in pairs(hero_animations) do
    local frames = {}
    for i = 1, info.frames do frames[i] = i end

    M[string.lower(hero) .. "_" .. anim_name] = {
      path = string.format("assets/raw/tiny-hero/%s/%s_%s.png", dir, hero, info.suffix),
      frame_width = 32,
      frame_height = 32,
      frame_count = info.frames,
      animations = {
        [anim_name] = { frames = frames, time = info.time },
      },
    }
  end
end

-- Swamp tileset: 1 Tiles/Tileset.png is 320x192 = 10x6 grid of 32x32 tiles (60 tiles),
-- matching the 60 individual Tile_01..Tile_60.png files in the same folder.
M.swamp_tileset = {
  path = "assets/raw/swamp-tileset/1 Tiles/Tileset.png",
  frame_width = 32,
  frame_height = 32,
  columns = 10,
  rows = 6,
  tile_count = 60,
}

-- Swamp background: full composite + 5 parallax layers, all 576x324.
M.swamp_background = {
  path = "assets/raw/swamp-tileset/2 Background/Background.png",
  width = 576,
  height = 324,
}

M.swamp_background_layers = {}
for i = 1, 5 do
  M.swamp_background_layers[i] = {
    path = string.format("assets/raw/swamp-tileset/2 Background/Layers/%d.png", i),
    width = 576,
    height = 324,
  }
end

-- Ground tiles (32x32, verified): top row uses Tile_02, every row beneath uses Tile_12.
M.ground_tile_top = {
  path = "assets/raw/swamp-tileset/1 Tiles/Tile_02.png",
  width = 32,
  height = 32,
}
M.ground_tile_fill = {
  path = "assets/raw/swamp-tileset/1 Tiles/Tile_12.png",
  width = 32,
  height = 32,
}

-- Obstacle boxes: sizes verified with image:getWidth()/getHeight(), they are
-- not uniform (27-34 wide, 26-28 tall), so each is recorded individually.
local box_sizes = {
  { width = 34, height = 28 },
  { width = 34, height = 27 },
  { width = 27, height = 26 },
  { width = 33, height = 26 },
  { width = 34, height = 27 },
  { width = 27, height = 26 },
}
for i, size in ipairs(box_sizes) do
  M["box" .. i] = {
    path = string.format("assets/raw/swamp-tileset/3 Objects/Boxes/%d.png", i),
    width = size.width,
    height = size.height,
  }
end

-- Grass decoration: sizes verified with image:getWidth()/getHeight(), small and varied.
local grass_sizes = {
  { width = 17, height = 18 },
  { width = 17, height = 16 },
  { width = 14, height = 16 },
  { width = 12, height = 12 },
  { width = 11, height = 13 },
  { width = 11, height = 9 },
  { width = 7, height = 14 },
  { width = 8, height = 14 },
  { width = 6, height = 8 },
  { width = 9, height = 11 },
}
for i, size in ipairs(grass_sizes) do
  M["grass" .. i] = {
    path = string.format("assets/raw/swamp-tileset/3 Objects/Grass/%d.png", i),
    width = size.width,
    height = size.height,
  }
end

-- Bird flap cycle: 3 separate frame images (34x24 each, verified), not a sheet.
local bird_frames = { "downflap", "midflap", "upflap" }
for i, name in ipairs(bird_frames) do
  M["bird" .. i] = {
    path = string.format("assets/raw/bird/bluebird-%s.png", name),
    width = 34,
    height = 24,
  }
end

-- Sound effects: place files under assets/raw/audio/ using these exact names.
M.sounds = {
  jump = { path = "assets/raw/audio/jump.wav" },
  hit = { path = "assets/raw/audio/hit.wav" },
  gameover = { path = "assets/raw/audio/gameover.mp3" },
  start = { path = "assets/raw/audio/start.mp3" },
  bgm = { path = "assets/raw/audio/bgm.wav" },
}

return M
