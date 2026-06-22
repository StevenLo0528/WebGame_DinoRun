# LÖVE2D Runner Game - Skill Guide

## Project Overview
This is an endless runner game built with LÖVE2D (Lua), inspired by the Chrome Dinosaur Game. The game uses pixel art sprites and tilesets from itch.io.

## Tech Stack
- **Engine**: LÖVE2D (version 11.x)
- **Language**: Lua 5.1
- **Target**: Web (index.html) + Desktop (.love)
- **Assets**: Pixel art sprites and tilesets

## Core Game Mechanics

### Runner Game Pattern
```lua
-- Player auto-runs right, jumps over obstacles
-- Score based on distance
-- Game over when hitting obstacle

Player:
  - x: auto-increases with game speed
  - y: affected by gravity and jump
  - velocity_y: vertical velocity
  - is_jumping: jump state flag

Obstacles:
  - x: moves left with world scroll
  - y: fixed ground position
  - type: spike, rock, etc.
  - collision: rectangle collision check
```

### Physics Constants (src/data/game.lua)
```lua
return {
  -- Physics
  gravity = 2000,           -- downward acceleration
  jump_velocity = -800,     -- upward jump force
  ground_y = 400,           -- ground level (from top)
  
  -- Game
  base_speed = 300,         -- horizontal auto-run speed
  speed_increment = 5,      -- speed increase per second
  max_speed = 600,          -- maximum speed
  
  -- Obstacles
  min_obstacle_gap = 1.5,   -- minimum seconds between obstacles
  max_obstacle_gap = 3.0,   -- maximum seconds between obstacles
  obstacle_width = 32,      -- pixel width
  obstacle_height = 32,     -- pixel height
  
  -- Player
  player_width = 32,
  player_height = 32,
  hitbox_padding = 4,       -- reduce hitbox for better feel
}
```

## Data Structures

### Game State
```lua
Game = {
  state = "start",          -- "start" | "playing" | "gameover"
  score = 0,
  distance = 0,
  speed = 300,
  
  player = nil,             -- Player instance
  obstacles = {},           -- Array of Obstacle instances
  last_obstacle_time = 0,   -- Timestamp
  
  -- Assets
  sprites = {},             -- Loaded spritesheets
  animations = {},          -- Animation states
}
```

### Player Entity
```lua
Player = {
  x = 100,
  y = ground_y,
  velocity_y = 0,
  is_jumping = false,
  animation = "idle",       -- "idle" | "run" | "jump"
  frame_time = 0,           -- Animation frame timer
  current_frame = 0,
}

-- Methods
Player.new(x, y)            -- Constructor
Player:update(dt)           -- Update physics
Player:jump()               -- Trigger jump
Player:draw()               -- Draw sprite
```

### Obstacle Entity
```lua
Obstacle = {
  x = 0,
  y = ground_y,
  width = 32,
  height = 32,
  type = "spike",           -- "spike" | "rock" | "log"
  animation = "idle",
}

-- Methods
Obstacle.new(x, y, type)    -- Constructor
Obstacle:update(dt)         -- Move left
Obstacle:draw()             -- Draw sprite
Obstacle:collidesWith(player) -- Collision check
```

### Asset Mapping (src/data/assets.lua)
```lua
return {
  -- Hero Sprites
  hero = {
    path = "assets/raw/tiny-hero/hero.png",
    frame_width = 32,
    frame_height = 32,
    animations = {
      idle = { frames =, time = 0.5 },[1]
      run = { frames =, time = 0.3 },[2][3][4][1]
      jump = { frames =, time = 0.5 },[5]
    },
  },
  
  -- Swamp Tileset
  ground = {
    path = "assets/raw/swamp-tileset/ground.png",
    frame_width = 32,
    frame_height = 32,
    tile_count = 16,
  },
  
  -- Obstacles
  spike = {
    path = "assets/raw/tiny-hero/obstacles.png",
    frame_width = 32,
    frame_height = 32,
    frame_index = 1,
  },
  
  rock = {
    path = "assets/raw/tiny-hero/obstacles.png",
    frame_width = 32,
    frame_height = 32,
    frame_index = 2,
  },
}
```

## System Architecture

### src/systems/state.lua
```lua
-- Manages game states
State = {}

State.init()                -- Initialize game
State.set(new_state)        -- Change state
State.update(dt)            -- Update state logic
State.draw()                -- Render state UI
```

### src/systems/input.lua
```lua
-- Handles keyboard input
Input = {}

Input.init()                -- Setup input handlers
Input.is_jump_pressed()     -- Check jump input
Input.handle_keypressed(key) -- Handle key press
```

### src/systems/player.lua
```lua
-- Player physics and movement
PlayerSystem = {}

PlayerSystem.init()         -- Create player
PlayerSystem.update(dt)     -- Update physics
PlayerSystem.jump()         -- Trigger jump
PlayerSystem.draw()         -- Render player
```

### src/systems/world.lua
```lua
-- World scrolling and obstacle generation
WorldSystem = {}

WorldSystem.init()          -- Initialize world
WorldSystem.update(dt)      -- Scroll world, spawn obstacles
WorldSystem.get_speed()     -- Get current speed
WorldSystem.draw()          -- Render background/tiles
```

### src/systems/obstacles.lua
```lua
-- Obstacle management
ObstacleSystem = {}

ObstacleSystem.init()       -- Initialize
ObstacleSystem.update(dt)   -- Move obstacles, remove off-screen
ObstacleSystem.spawn()      -- Create new obstacle
ObstacleSystem.check_collision(player) -- Check collisions
ObstacleSystem.draw()       -- Render all obstacles
```

### src/systems/render.lua
```lua
-- Centralized rendering
RenderSystem = {}

RenderSystem.init()         -- Setup render settings
RenderSystem.draw_background() -- Draw background
RenderSystem.draw_ground()  -- Draw ground tiles
RenderSystem.draw_player(player) -- Draw player
RenderSystem.draw_obstacles(obstacles) -- Draw obstacles
RenderSystem.draw_score(score) -- Draw score UI
RenderSystem.draw_ui()      -- Draw UI overlays
```

### src/systems/score.lua
```lua
-- Score tracking
ScoreSystem = {}

ScoreSystem.init()          -- Initialize
ScoreSystem.update(dt)      -- Update score based on distance
ScoreSystem.add_distance(dt) -- Add distance
ScoreSystem.get_score()     -- Get current score
ScoreSystem.draw()          -- Render score UI
```

## Asset Loading Pattern

### Loading Spritesheets
```lua
-- Load image
local img = love.graphics.newImage(asset.path)

-- Create animation frames
local frames = {}
for i = 1, asset.frame_count do
  local frame = love.graphics.newSpriteBatch(img)
  -- Set frame rectangle based on frame_width, frame_height
  frames[i] = frame
end

-- Store in Game.sprites[asset_name]
```

### Animation System
```lua
-- Animation state
animation = {
  name = "run",
  frames = {,,, },[3][4][1][2]
  current_frame = 1,
  frame_time = 0,
  total_time = 0.3,
}

-- Update animation
function animation:update(dt)
  self.frame_time += dt
  if self.frame_time >= self.total_time do
    self.frame_time = 0
    self.current_frame = (self.current_frame % len(frames)) + 1
  end
end
```

## Collision Detection

### Rectangle Collision
```lua
function collides(a, b)
  return a.x < b.x + b.width and
         a.x + a.width > b.x and
         a.y < b.y + b.height and
         a.y + a.height > b.y
end

-- With hitbox padding
function collidesWithHitbox(player, obstacle)
  local padding = game.hitbox_padding
  return player.x + padding < obstacle.x + obstacle.width - padding and
         player.x + player.width - padding > obstacle.x + padding and
         player.y + padding < obstacle.y + obstacle.height - padding and
         player.y + player.height - padding > obstacle.y + padding
end
```

## Physics Implementation

### Gravity and Jump
```lua
function Player:update(dt)
  -- Apply gravity
  self.velocity_y += game.gravity * dt
  self.y += self.velocity_y * dt
  
  -- Ground collision
  if self.y >= game.ground_y then
    self.y = game.ground_y
    self.velocity_y = 0
    self.is_jumping = false
  end
end

function Player:jump()
  if not self.is_jumping then
    self.velocity_y = game.jump_velocity
    self.is_jumping = true
  end
end
```

### Auto-Run Movement
```lua
function WorldSystem:update(dt)
  -- Increase speed over time
  self.speed = math.min(self.speed + game.speed_increment * dt, game.max_speed)
  
  -- Move obstacles left
  for obstacle in self.obstacles do
    obstacle.x -= self.speed * dt
  end
  
  -- Remove off-screen obstacles
  self.obstacles = filter(self.obstacles, o => o.x + o.width > 0)
end
```

## Obstacle Spawning Logic

### Random Interval Spawning
```lua
function WorldSystem:update(dt)
  self.last_obstacle_time += dt
  
  if self.last_obstacle_time >= self.next_obstacle_gap then
    self.spawn()
    self.last_obstacle_time = 0
    self.next_obstacle_gap = random(
      game.min_obstacle_gap,
      game.max_obstacle_gap
    )
  end
end

function WorldSystem:spawn()
  local x = 800  -- Screen width + buffer
  local y = game.ground_y
  local type = random("spike", "rock", "log")
  
  local obstacle = Obstacle.new(x, y, type)
  self.obstacles.append(obstacle)
end
```

## Score System

### Distance-Based Score
```lua
function ScoreSystem:update(dt)
  local distance = self.speed * dt
  self.distance += distance
  self.score = math.floor(self.distance / 10)
end

function ScoreSystem:draw()
  love.graphics.print(
    "Score: " .. self.score,
    20, 20
  )
end
```

## Game State Transitions

### State Machine
```lua
function State:update(dt)
  if self.state == "start" then
    -- Show title, wait for input
    if Input.is_jump_pressed() then
      self.set("playing")
      Game.player = Player.new(100, game.ground_y)
    end
  
  elseif self.state == "playing" then
    -- Update player, obstacles, score
    if ObstacleSystem.check_collision(Game.player) then
      self.set("gameover")
    end
  
  elseif self.state == "gameover" then
    -- Show score, wait for restart
    if Input.is_jump_pressed() then
      self.set("start")
      Game.score = 0
      Game.obstacles = {}
    end
  end
end
```

## Web Build Process

### Creating .love File
```bash
# 1. Navigate to project root
cd love2d-runner-game

# 2. Create .love archive (rename to .zip for zipping)
zip -r game.love . -x "*.git*" -x "*.love*"
```

### Web Conversion Options

#### Option 1: love2d-web
```bash
# Requires Node.js
npm install love2d-web
love2d-web game.love -o build/web/
```

#### Option 2:love.js (emscripten)
```bash
# Compile LOVE to JavaScript
# Follow love.js documentation
```

#### Option 3: Custom HTML Wrapper
```html
<!-- build/web/index.html -->
<!DOCTYPE html>
<html>
<head>
  <title>LOVE2D Runner</title>
  <script src="love.js"></script>
</head>
<body>
  <script>
    Love.init('game.love');
    Love.run();
  </script>
</body>
</html>
```

## Debugging Checklist

### Visual Issues
1. Check sprite coordinates (x, y)
2. Verify origin point (default: top-left)
3. Confirm scale is 1.0
4. Check draw order (background first, then entities)

### Physics Issues
1. Verify dt is passed to all update functions
2. Check gravity/jump values in game.lua
3. Confirm ground_y is correct
4. Test collision hitbox padding

### Animation Issues
1. Check frame_width and frame_height
2. Verify frame count matches animations
3. Confirm frame_time accumulates correctly
4. Check current_frame wrapping

### Loading Issues
1. Verify asset paths are case-sensitive
2. Check assets exist in assets/raw/
3. Confirm image dimensions match mapping
4. Test with love.graphics.newImage()

## Testing Commands

### Run Locally
```bash
# Install LOVE2D first
# Then run:
love love2d-runner-game/
```

### Quick Test
```lua
-- In love.update(dt), add debug output:
function love.update(dt)
  print("Player Y:", Game.player.y)
  print("Speed:", WorldSystem.speed)
  print("Obstacles:", #ObstacleSystem.obstacles)
end
```

## Common Patterns

### Lua Table Utilities
```lua
-- Filter array
function filter(array, predicate)
  local result = {}
  for item in array do
    if predicate(item) then
      result.append(item)
    end
  end
  return result
end

-- Random number
function random(a, b)
  return math.floor(math.random() * (b - a + 1)) + a
end

-- Random from array
function random_choice(array)
  return array[random(1, len(array))]
end
```

### LOVE2D Setup
```lua
-- conf.lua
function love.configload(config)
  config.window.width = 800
  config.window.height = 600
  config.window.title = "LOVE2D Runner"
end
```

## File Change Guidelines

### When Modifying Code
1. Explain what changed
2. Mention which systems are affected
3. Provide test instructions
4. Update related data tables if needed

### When Adding Features
1. Start with data tables in src/data/
2. Add system methods in src/systems/
3. Update render.lua for visualization
4. Test incrementally

### When Fixing Bugs
1. Read the error message
2. Find the file and line
3. Read full file context
4. Apply targeted fix
5. Explain what to verify

## Project-Specific Notes

### Asset Sources
- Hero: https://free-game-assets.itch.io/free-tiny-hero-sprites-pixel-art
- Swamp: https://free-game-assets.itch.io/free-swamp-2d-tileset-pixel-art

### Expected Asset Structure
assets/raw/
tiny-hero/
hero.png # 200x200 frames
obstacles.png # 200x200 frames
swamp-tileset/
ground.png # 200x200 tiles
background.png # Background image