-- src/systems/audio.lua - sound effect and music playback
local AudioSystem = {}

AudioSystem.sounds = {}
AudioSystem.music = nil

function AudioSystem.init()
  print("AudioSystem initialized")
end

function AudioSystem.load_assets()
  local assets = require("src.data.assets")

  for key, asset in pairs(assets.sounds) do
    if key ~= "bgm" then
      local ok, sound = pcall(love.audio.newSource, asset.path, "static")
      if ok then
        AudioSystem.sounds[key] = sound
        print("Loaded sound:", key, "from", asset.path)
      else
        print("Failed to load sound:", key, "from", asset.path)
      end
    end
  end

  local bgm_asset = assets.sounds.bgm
  if bgm_asset then
    local ok, music = pcall(love.audio.newSource, bgm_asset.path, "stream")
    if ok then
      music:setLooping(true)
      AudioSystem.music = music
      print("Loaded sound:", "bgm", "from", bgm_asset.path)
    else
      print("Failed to load sound:", "bgm", "from", bgm_asset.path)
    end
  end
end

function AudioSystem.play(key)
  local sound = AudioSystem.sounds[key]
  if sound then
    sound:stop()
    sound:play()
  end
end

function AudioSystem.play_music()
  if AudioSystem.music and not AudioSystem.music:isPlaying() then
    AudioSystem.music:play()
  end
end

function AudioSystem.stop_music()
  if AudioSystem.music then
    AudioSystem.music:stop()
  end
end

return AudioSystem
