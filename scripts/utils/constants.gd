## Global game constants.
## Autoloaded as `Constants` — access values via `Constants.PLAYER_SPEED`, etc.
## Do NOT add `class_name` here: the autoload already exposes the global name.
extends Node

# --- Player ---
const PLAYER_SPEED := 320.0
const PLAYER_MAX_HP := 100
const PLAYER_START_DAMAGE := 10
const PLAYER_FIRE_RATE := 0.45        # seconds between shots
const PLAYER_RADIUS := 24.0
const PLAYER_HIT_INVULN := 0.8        # seconds of i-frames after taking a hit

# --- Rocket ---
const ROCKET_SPEED := 700.0
const ROCKET_DAMAGE := 10
const ROCKET_RADIUS := 8.0

# --- Enemies ---
const WALKER_HP := 8
const WALKER_SPEED := 90.0
const WALKER_DAMAGE := 8
const WALKER_SCORE := 10

const SHOOTER_HP := 6
const SHOOTER_SPEED := 70.0
const SHOOTER_DAMAGE := 14
const SHOOTER_SCORE := 20
const SHOOTER_PREFERRED_DISTANCE := 420.0
const SHOOTER_FIRE_RATE := 2.4
const ENEMY_BULLET_SPEED := 340.0
const ENEMY_BULLET_DAMAGE := 14

const TANK_HP := 24
const TANK_SPEED := 45.0
const TANK_DAMAGE := 20
const TANK_SCORE := 50

const BOSS_HP := 200
const BOSS_SPEED := 40.0
const BOSS_DAMAGE := 25
const BOSS_SCORE := 500
const BOSS_FIRE_RATE := 1.2

# --- Waves & Progression ---
const STAT_BOOST_INTERVAL := 2        # every N waves
const ABILITY_UNLOCK_INTERVAL := 5    # every N waves
const BOSS_WAVE_INTERVAL := 10        # boss every N waves
const WAVE_INTERMISSION := 2.0        # rest gap between waves (seconds)

const ENEMY_HP_GROWTH := 0.07         # +7% hp per wave
const ENEMY_SPEED_GROWTH := 0.03      # +3% speed per wave
const WAVE_BASE_ENEMIES := 3
const WAVE_ENEMY_GROWTH := 0.6        # enemies gained per wave
const WAVE_MAX_ENEMIES := 12          # hard cap per wave

# --- Abilities ---
const SHIELD_DURATION := 3.0
const HEAL_AMOUNT := 35
const MULTISHOT_COUNT := 3
const MULTISHOT_SPREAD_DEG := 14.0
const MULTISHOT_CHARGES := 1          # shots granted per multi-shot use

# --- Screen / Arena ---
const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0
const PLAYER_SPAWN := Vector2(140.0, 360.0)
const ENEMY_SPAWN_X := 1340.0
const SPAWN_MARGIN_Y := 80.0
const DESPAWN_X := -120.0

# --- Collision layers (bit values) ---
const LAYER_PLAYER := 1
const LAYER_ENEMIES := 2
const LAYER_WORLD := 4
const LAYER_PROJECTILES := 8
const LAYER_COLLECTIBLES := 16
