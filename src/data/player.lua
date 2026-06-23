-- src/data/player.lua - per-character animation tables, derived from assets.lua
-- frame_width/frame_height are intentionally absent here: they get filled in
-- by RenderSystem.load_assets() once the actual sprite sheet is loaded and
-- measured (image:getWidth()/getHeight()), not assumed ahead of time.
local assets = require("src.data.assets")

local character_names = { "pink_monster", "owlet_monster", "dude_monster" }

local display_names = {
  pink_monster = "Pink Monster",
  owlet_monster = "Owlet Monster",
  dude_monster = "Dude Monster",
}

local characters = {}
for _, name in ipairs(character_names) do
  characters[name] = {}
  local prefix = name .. "_"
  for key, asset in pairs(assets) do
    if type(key) == "string" and key:sub(1, #prefix) == prefix then
      for anim_name, anim_def in pairs(asset.animations) do
        characters[name][anim_name] = {
          path = asset.path,
          frame_count = asset.frame_count,
          frames = anim_def.frames,
          time = anim_def.time,
        }
      end
    end
  end
end

return {
  default_character = "pink_monster",
  order = character_names,
  display_names = display_names,
  characters = characters,
}
