# LÖVE2D Runner Game - Claude Code Instructions

You are working on a LÖVE2D browser runner game in Lua, inspired by the Dinosaur Game.
This is an endless runner with pixel art sprites and tilesets.

## Project Goals
- Build a polished, data-driven endless runner game
- Keep gameplay code modular and testable
- Prefer simple, readable Lua over clever abstractions
- Support packaging into .love and web build with index.html
- Enable Claude Code to auto-debug and fix issues

## Core Constraints
- Use LÖVE 11.x APIs only
- Do not put game logic in main.lua except bootstrap
- Do not hardcode balance values inside update loops
- Keep all content data in tables under src/data/
- Avoid global state except LOVE callbacks and a single Game table

## Architecture Rules

### System Separation
Separate these systems into individual files under src/systems/:
- **state**: Game states (start, playing, gameover)
- **input**: Keyboard input handling
- **player**: Player movement and physics
- **world**: World scrolling and obstacle generation
- **obstacles**: Obstacle types and spawning logic
- **render**: All drawing operations
- **score**: Score tracking and display
- **audio**: Sound effects (optional)

### File Structure
main.lua # Bootstrap only
conf.lua # LOVE configuration
src/
data/
assets.lua # Asset mapping file
obstacles.lua # Obstacle definitions
player.lua # Player configuration
game.lua # Game balance values
systems/
state.lua # Game state management
input.lua # Input handling
player.lua # Player physics
world.lua # World scrolling
obstacles.lua # Obstacle management
render.lua # Rendering system
score.lua # Score system
assets/
raw/ # Original asset files (unchanged)
sprites/ # Processed spritesheets


### Entity Constructors
- Every entity type must have a constructor (e.g., `Player.new()`, `Obstacle.new()`)
- Use Lua classes with `metatable` pattern

### Time-Based Behavior
- All time-based behavior must use `dt` (delta time)
- Frame rate independent movement

### Rendering Separation
- Keep rendering free of gameplay mutation
- All draw calls in render system only

## Asset Rules

### Sprite Inspection
- Never assume spritesheet frame sizes
- Before writing loader code, inspect image dimensions and frame counts
- Use `image:getWidth()` and `image:getHeight()` to check

### Asset Mapping
- Use `src/data/assets.lua` for every asset pack
- Map asset names to file paths and frame info

### Asset Organization
- Keep raw assets unchanged in `assets/raw/`
- Generated or renamed runtime assets go in `assets/sprites/`

### Required Assets
- **Hero Sprites**: `free-tiny-hero-sprites-pixel-art/`
  - Idle, run, jump animations
- **Swamp Tileset**: `free-swamp-2d-tileset-pixel-art/`
  - Ground tiles, background tiles

## Debug Rules

### When a Bug is Reported
1. Inspect the smallest relevant file first
2. Reproduce with the simplest possible scenario
3. Prefer a targeted fix over refactoring unrelated systems
4. If visuals look wrong, verify:
   - Coordinates
   - Origin points
   - Scale values
   - Draw order

### Auto-Debug Workflow
- Claude should:
  1. Read the error message
  2. Find the file and line mentioned
  3. Read the full file content
  4. Identify the issue
  5. Propose a fix
  6. Apply the fix
  7. Test by explaining what to check

## Packaging Rules

### .love Package
- `main.lua` must be at the root of the .love archive
- Include `conf.lua` at root
- Include all `src/` and `assets/` directories

### Web Build
- Build web output with `index.html` as the entry point
- Use `love2d-web` or similar tool to convert .love to web
- Verify case-sensitive file paths before release
- Output to `build/web/` directory

### Build Commands
```bash
# Create .love file
zip -r game.love . -x "*.git*"

# Build web version (requires love2d-web or similar)
# Follow tool-specific instructions
```

## Game Mechanics (Dinosaur Game Style)

### Core Mechanics
- **Auto-run**: Player moves right automatically
- **Jump**: Press space/up to jump over obstacles
- **Obstacles**: Spikes/rocks that appear at random intervals
- **Score**: Based on distance traveled
- **Game Over**: Hit an obstacle → game ends

### Physics Values (in src/data/game.lua)
- Player speed: auto-run horizontal speed
- Jump velocity: vertical jump force
- Gravity: downward acceleration
- Ground y-coordinate: fixed ground level

### Obstacle Generation
- Random interval between obstacles
- Minimum gap to ensure playable jump
- Optional: increasing speed over time

## Output Expectations

### When Changing Code
- Explain what changed
- What to test after the change

### When Adding a Feature
- Update related data tables
- Update docs if needed

### When Unsure
- Ask for the smallest missing detail
- Don't assume complex requirements

## Claude Code Workflow

### For New Feature Development
1. Read existing architecture in this file
2. Check src/data/ for relevant data tables
3. Create minimal implementation first
4. Test and iterate

### For Bug Fixing
1. Read error message
2. Find affected file
3. Read full file
4. Identify root cause
5. Apply targeted fix
6. Explain what to verify

### For Code Review
1. Check against architecture rules
2. Verify no hardcoded values
3. Ensure modular design
4. Suggest improvements if needed

## Quick Reference

### LOVE Callbacks
```lua
function love.load()
  -- Initialize game
end

function love.update(dt)
  -- Update game state (dt = delta time)
end

function love.draw()
  -- Render everything
end

function love.keypressed(key)
  -- Handle input
end
```

### Common Patterns
```lua
-- Constructor pattern
Player = {}
Player.__index = Player

function Player.new(x, y)
  local self = setmetatable({}, Player)
  self.x = x
  self.y = y
  return self
end

-- Update with dt
function self:update(dt)
  self.x = self.x + self.speed * dt
end
```

## Asset Paths (after download)
- Hero: `assets/raw/tiny-hero/`
- Swamp: `assets/raw/swamp-tileset/`

Verify exact folder names after downloading assets from itch.io.