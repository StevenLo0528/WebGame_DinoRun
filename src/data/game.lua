-- src/data/game.lua - balance values, no logic
return {
  player_speed = 300,
  jump_velocity = -600,
  gravity = 1400,
  ground_y = 468,
  player_width = 64,
  player_height = 64,
  hitbox_padding = 8,

  obstacle_min_interval = 1.0,
  obstacle_max_interval = 2.2,
  obstacle_scale = 2,

  score_per_second = 10,
  speed_per_score = 0.5,

  font_size = 36,
}
