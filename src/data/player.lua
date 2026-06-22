-- src/data/player.lua - per-character animation tables, derived from assets.lua
local assets = require("src.data.assets")

local character_names = { "pink_monster", "owlet_monster", "dude_monster" }

local characters = {}
for _, name in ipairs(character_names) do
  characters[name] = {}
  local prefix = name .. "_"
  for key, asset in pairs(assets) do
    if type(key) == "string" and key:sub(1, #prefix) == prefix then
      for anim_name, anim_def in pairs(asset.animations) do
        characters[name][anim_name] = {
          path = asset.path,
          frame_width = asset.frame_width,
          frame_height = asset.frame_height,
          frames = anim_def.frames,
          time = anim_def.time,
        }
      end
    end
  end
end

return {
  default_character = "pink_monster",
  characters = characters,
}
