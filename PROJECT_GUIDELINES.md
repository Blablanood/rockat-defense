# Godot 2D Game — Project Guidelines

> **Strict rules for all future work on this project.** Every code change, asset, and task must follow these guidelines unless explicitly overridden by the user.

> **Living Document:** This file may be modified/updated by the AI agent whenever it feels necessary to keep the guidelines aligned with the project's evolution. When adding or changing rules, append a changelog entry at the bottom.

---

## 1. Engine & Language

- **Engine:** Godot 4.x (latest stable)
- **Language:** GDScript (typed where possible)
- **Rendering:** 2D only — use the 2D renderer, no 3D nodes in gameplay scenes
- **Physics:** Godot Physics 2D (default)
- **Target framerate:** 60 FPS (cap or match display)

---

## 2. Project Structure

```
project/
├── project.godot
├── icon.svg
├── scenes/              # All .tscn scene files
│   ├── main/            # Entry point, menus, level loader
│   ├── player/          # Player character scenes
│   ├── enemies/         # Enemy scenes
│   ├── levels/          # Level scenes
│   ├── ui/              # UI scenes (HUD, menus, dialogs)
│   └── effects/         # Particle/effect scenes
├── scripts/             # Standalone .gd scripts (autoloads, utils)
│   ├── autoloads/       # Singletons (GameManager, AudioManager, etc.)
│   ├── components/      # Reusable components (Health, Movement, etc.)
│   └── utils/           # Helper functions, constants
├── assets/              # Raw assets (sprites, audio, fonts)
│   ├── sprites/
│   ├── audio/
│   │   ├── sfx/
│   │   └── music/
│   ├── fonts/
│   └── tilesets/
├── resources/           # .tres resource files (themes, data, etc.)
├── tests/               # Test scenes/scripts (if applicable)
└── docs/                # Design docs, GDD, notes
```

### Rules
- One scene per file. Never embed complex scenes inside other scenes without instancing.
- Keep `scenes/` and `scripts/` mirroring each other where it makes sense.
- No loose files in the root besides `project.godot`, `icon.svg`, and this guidelines file.

---

## 3. Naming Conventions

| Item | Convention | Example |
|------|-----------|---------|
| Scene files | `snake_case.tscn` | `player_character.tscn` |
| Script files | `snake_case.gd` | `player_controller.gd` |
| Node names | `PascalCase` | `PlayerSprite`, `HealthBar` |
| Variables | `snake_case` | `move_speed`, `current_health` |
| Constants | `UPPER_SNAKE_CASE` | `MAX_HEALTH`, `GRAVITY` |
| Functions | `snake_case` | `take_damage()`, `spawn_enemy()` |
| Signals | `snake_case` past tense | `health_changed`, `enemy_died` |
| Classes (class_name) | `PascalCase` | `PlayerController`, `EnemyBase` |
| Resource files | `snake_case.tres` | `player_stats.tres` |
| Asset files | `snake_case` + extension | `player_idle.png`, `jump_sfx.wav` |

### GDScript Specific
- Always use **static typing** (`var x: int = 0`, `func foo() -> void:`).
- Use `@export` for inspector-editable properties.
- Use `@onready` for node references fetched in `_ready()`.
- Prefer `class_name` for reusable scripts.
- Avoid `get_node()` with long paths; use `@onready` or unique names (`%NodeName`).

---

## 4. Scene & Node Organization

- **Root node** of a scene should be a meaningful type (`CharacterBody2D`, `Node2D`, `Control`, etc.), not a generic `Node`.
- Use **groups** for categorization (e.g., `"enemies"`, `"collectibles"`, `"player"`).
- Use **unique names** (`%`) for nodes that are frequently accessed.
- Keep node trees shallow — prefer composition over deep nesting.
- Separate concerns: a scene should do one thing well (Single Responsibility).

---

## 5. Scripting Rules (GDScript)

- Every script must have a clear purpose stated in a top comment.
- Keep functions short (under ~30 lines). Extract helpers.
- Use signals for decoupled communication; avoid direct node coupling where possible.
- Never use `process()` for one-time logic; use signals or `_ready()`.
- Disable `_process` / `_physics_process` when not needed (`set_process(false)`).
- Use `delta` in physics/movement calculations; never assume fixed framerate.
- Avoid magic numbers — define constants at the top of the script.
- Comment *why*, not *what*.

---

## 6. Input

- All input actions defined in **Project Settings → Input Map**.
- Action names: `snake_case` (e.g., `move_left`, `jump`, `attack`, `interact`).
- Never hardcode key codes; always use `Input.is_action_pressed()` / `Input.is_action_just_pressed()`.
- Support both keyboard and (where applicable) gamepad.

---

## 7. Physics & Collisions

- Define collision layers in Project Settings with clear names.
- Player: Layer 1, Mask: world + enemies + collectibles
- Enemies: Layer 2, Mask: world + player
- World/Tiles: Layer 3, Mask: none
- Collectibles: Layer 4, Mask: none
- Use `Area2D` for triggers and pickups, `CharacterBody2D` for movers.
- Never move physics bodies via `position` directly; use `move_and_slide()`.

---

## 8. Assets

- **Sprites:** PNG, power-of-two where possible, consistent pixel scale.
- **Audio:** OGG for music, WAV/OGG for SFX.
- **Fonts:** TTF/OTF.
- Import settings: set filter to **Nearest** for pixel art, **Linear** for smooth art. Decide once and stay consistent.
- Keep source files (PSD, Aseprite, etc.) outside the Godot project or in `assets/_source/` (gitignored).

---

## 9. Autoloads (Singletons)

Register in Project Settings → Autoload. Naming: `PascalCase` node name, script `snake_case.gd`.

Suggested autoloads:
- `GameManager` — game state, score, level progression
- `AudioManager` — SFX/music playback
- `SceneManager` — scene transitions, loading screens
- `InputManager` — (optional) remapping, input state

Rules:
- Autoloads must not hold references to scene-specific nodes.
- Keep autoloads stateless where possible; persist state via resources/saves.

---

## 10. Version Control

- Use **Git**. Commit early and often.
- `.gitignore` must exclude: `.godot/`, `*.import`, export builds, OS files.
- Commit messages: `[type] short description` (e.g., `[feat] add player jump`, `[fix] enemy collision`).
- Never commit broken scenes that fail to load.
- Branch strategy: `main` (stable) + feature branches.

---

## 11. Performance

- Use object pooling for frequently spawned objects (bullets, enemies).
- Disable processing on off-screen or inactive nodes.
- Use `VisibleOnScreenNotifier2D` to pause off-screen logic.
- Profile with Godot's built-in profiler before optimizing.
- Avoid `get_tree().get_nodes_in_group()` every frame; cache results.

---

## 12. UI / UX

- All UI in `scenes/ui/`.
- Use `Control` nodes and anchors for responsive layout.
- Theme resources (`.tres`) for consistent styling.
- Separate UI logic from game logic.
- Show loading screens for scene transitions.

---

## 13. Save System

- Use `ResourceSaver` / `ResourceLoader` or `FileAccess` with JSON.
- Save files go to `user://` (never `res://`).
- Version save data; handle migration gracefully.

---

## 14. Testing & Debug

- Use `print()` sparingly; remove before release.
- Use `assert()` for invariants during development.
- Create debug scenes for isolated testing of mechanics.
- Test on target platforms early.

---

## 15. Documentation

- Each major system gets a doc in `docs/`.
- Update this guidelines file when new rules are established.
- Keep a `CHANGELOG.md` for notable changes.

---

## 16. Game-Specific Notes

### Game Identity
- **Game Title:** (TBD — should include cat + rocket launcher elements)
- **Genre:** Stationary shooter / wave defense
- **Core Mechanic:** Player (a cat) floats on the left side, shoots at enemies approaching from the right. Dodge incoming attacks by moving up/down/left/right. Counter-attack with weapons. Survive waves of enemies.
- **Art Style:** Cute, cozy, cartoonish
- **Target Platforms:** PC (Windows/Mac/Linux), Web (HTML5), Mobile (iOS/Android)

### Player Character
- The player character is a **cat**.
- Multiple cat characters/skins planned for the future.
- The cat **floats** (no gravity, no jumping) — movement is 4-directional (up/down/left/right) for dodging.
- Starting weapon: **Rocket Launcher** (early game).
- More weapons/abilities unlockable as upgrades.

### Combat & Movement
- **Movement:** 4-directional floating, no gravity. Used for dodging incoming attacks.
- **Combat:** Tap to shoot in a direction (directional shooting).
- **Progression:** Wave-based first; campaign mode later.
- **Upgrades:** Both stat upgrades (damage, health, fire rate, etc.) and new weapons/abilities between waves.

### Enemies & Waves
- Enemies approach from the right side.
- Waves of enemies with increasing difficulty.
- Boss waves possible (TBD).
- Power-ups possible (TBD).

### Suggested Title Ideas
- "Rocket Cat Defense"
- "Cat's Rocket Rampage"
- "Meow Missiles"
- "Purr-suit of Rockets"
- "Kitty Rocket Defense"

### Game-Specific Conventions
- Cat skins/characters go in `scenes/player/cats/` and `assets/sprites/cats/`.
- Starting weapon (rocket launcher) logic in `scenes/weapons/rocket_launcher.tscn`.
- Wave definitions stored as resources in `resources/waves/`.
- Upgrade definitions stored as resources in `resources/upgrades/`.

---

## 18. Build & Run

- **Engine binary:** Godot 4.7.2 stable at `~/.local/bin/godot` (symlink to `~/.local/opt/godot/godot`).
- **Main scene:** `res://scenes/ui/main_menu.tscn`
- **Run the game:** `godot --path .` (from the project root)
- **Run a specific scene:** `godot --path . res://scenes/main/game.tscn`
- **Import / validate:** `godot --headless --editor --quit --path .`
- **Smoke test:** `godot --headless --path . res://tests/smoke_test.tscn`
  - Must print `SMOKE TEST: N passed, 0 failed` and exit 0 before any phase is considered done.

### Controls
| Action | Keyboard | Mouse / Touch | Gamepad |
|--------|----------|---------------|---------|
| Move | WASD / Arrows | — | Left stick |
| Shoot | Space | Left click / tap | RT |
| Shield ability | 1 / Q | HUD button | — |
| Heal ability | 2 / E | HUD button | — |
| Multi-shot ability | 3 / R | HUD button | — |
| Pause | Esc / P | HUD pause button | Start |

---

## 19. Current Build Status

**MVP scaffold complete and playable (placeholder art).**

Implemented:
- Project settings, input map, collision layers, autoloads
- `Constants`, `Helpers`
- `GameManager`, `SceneManager`, `WaveManager`
- Player cat (4-dir float, mouse/tap aim, rocket launcher)
- Rocket + enemy bullet projectiles
- Enemies: Walker, Shooter, Tank, Boss (spawns every 10 waves)
- Arena with cozy house background and enemy instancing
- HUD (health, wave, score, ability buttons)
- Upgrade flow (stat boost every 2 waves, ability every 5 waves, choice shown before the wave)
- Abilities: Shield, Heal, Multi-shot (one-time use, stackable)
- Pause menu, game over screen, main menu, restart
- Tuned balance: walkers are one-shot early, shooters are fragile but hit harder, tanks are beefy but reduced
- Data-driven enemy registry (`EnemyTypes`) for easy additions
- On-screen pause button (HUD, top-right)
- Rest gap between waves (2s) with a big animated "Wave N" banner
- Enemies have overhead health bars and solid collision
- Rebalanced wave composition with slow per-type count ramps
- Headless smoke test (50 checks)

Known follow-ups (post-MVP):
- Real art (cat skins, enemies, environment), audio, mobile touch polish
- Boss only appears via wave composition; consider scripted intro/health bar
- Balance tuning after hands-on playtesting

---

## 20. Extending: New Enemy Types

Enemy types are data-driven via `scripts/utils/enemy_types.gd` (`EnemyTypes`).

**Introduction rule:** a new enemy type only appears **after a boss wave** (bosses every 10 waves).
- Waves 1–10: walkers only
- After wave 10 boss: shooters join (wave 11+)
- After wave 20 boss: tanks join (wave 21+)
- Future types: after wave 30 boss (31+), etc.

**To add an enemy:**
1. Create `scenes/enemies/<name>.tscn` with a script extending `EnemyBase` that overrides `_behavior()`.
2. In the script's `_init()` set base stats from `Constants`.
3. Add one entry to `EnemyTypes.TYPES` with the next post-boss `min_wave` and a count ramp:
   ```gdscript
   "<name>": {
       "scene": "res://scenes/enemies/<name>.tscn",
       "min_wave": 31, "weight": 1.0,
       "count_base": 1, "count_every": 8, "count_max": 2,
   },
   ```
The WaveManager and Arena pick it up automatically — no other edits needed.
Enemies without `count_base` (e.g. walker) are used as wave filler.

### Wave composition
- **Wave size:** `clamp(round(WAVE_BASE_ENEMIES + wave * WAVE_ENEMY_GROWTH), 3, WAVE_MAX_ENEMIES)` → base 3, +0.6/wave, cap 12.
- **Special types** spawn a tuned count: `clamp(count_base + (wave - min_wave) / count_every, .., count_max)`, so they start at exactly `count_base` on their unlock wave.
  - Shooters: 1 on wave 11, +1 every 6 waves, max 3.
  - Tanks: 1 on wave 21, +1 every 10 waves, max 2.
- **Walkers** fill the remainder.
- **Boss waves** (every 10): 1 boss + `2 + wave/10` walkers.

Example counts:
| Wave | Walkers | Shooters | Tanks | Total |
|------|---------|----------|-------|-------|
| 5 | 6 | 0 | 0 | 6 |
| 10 | 9 | 0 | 0 | 9 (boss wave: boss + 3) |
| 11 | 9 | 1 | 0 | 10 |
| 17 | 10 | 2 | 0 | 12 |
| 21 | 9 | 2 | 1 | 12 |
| 31 | 7 | 3 | 2 | 12 |

### Current balance (base values, before per-wave scaling)
| Enemy | HP | Contact/Bullet dmg | Score | Unlocks | Notes |
|-------|----|--------------------|-------|---------|-------|
| Walker | 8 | 8 (contact) | 10 | Wave 1 | One-shot at wave 1 |
| Shooter | 6 | 14 (bullet) | 20 | Wave 11 (after boss 1) | Fragile, hits hard, fires every 2.4s |
| Tank | 24 | 20 (contact) | 50 | Wave 21 (after boss 2) | Beefy but reduced from 90 |
| Boss | 200 | 25 (contact) | 500 | Every 10 waves | Scales per tier |

Per-wave HP growth: +7%/wave; speed growth +3%/wave.
All enemies have an overhead health bar and now physically collide with each other and the player.

---

## Changelog of Guidelines

| Date | Change |
|------|--------|
| 2026-11-27 | Initial guidelines created |
| 2026-11-27 | Added game-specific notes: cat character, rocket launcher starting weapon, wave defense gameplay, cute/cozy art style, cross-platform targets |
| 2026-11-27 | Added Rule 17: Guideline Maintenance — AI may update this file to keep it current |
| 2026-11-27 | Added living document note at top |
| 2026-11-27 | Built MVP scaffold (project, autoloads, player, enemies, waves, UI, upgrades, abilities); added Build & Run + Build Status sections |
| 2026-11-27 | Rebalanced enemies (one-shot early, shooter fragile/high-dmg, tank reduced); added EnemyTypes registry + §20; added on-screen pause button; smoke test now 38 checks |
| 2026-11-27 | Slower shooter fire rate (2.4s); new enemy types now gate behind boss waves (shooters wave 11+, tanks wave 21+); smoke test now 41 checks |
| 2026-11-27 | Added 2s rest gap between waves with animated centered "Wave N" banner; cleared leftover bullets during rest; smoke test now 42 checks |
| 2026-11-27 | Added enemy overhead health bars + physical collision; rebalanced wave composition (count ramps: 1 shooter wave 11, 1 tank wave 21, wave size cap 12); smoke test now 50 checks |

---

*This file is the source of truth for project conventions. When in doubt, follow it.*