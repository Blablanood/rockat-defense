# Rockat Defense

A cozy 2D endless wave-defense shooter starring a floating, rocket-launching cat defending its home.

**Status:** playable MVP with placeholder art and no audio. Built with **Godot 4.7.x**, **GDScript**, 2D (GL Compatibility renderer).

---

## Quick start

Requirements: Godot 4.7.x (standard build, not .NET).

```bash
# Run the game (from this folder)
godot --path .

# Validate all scripts/scenes import cleanly
godot --headless --editor --quit --path .

# Headless smoke test (must pass before shipping a change)
godot --headless --path . res://tests/smoke_test.tscn
# Expected: SMOKE TEST: 50 passed, 0 failed
```

If `godot` is not on your PATH, use the full executable path (e.g. `~/.local/bin/godot` on Linux, `/Applications/Godot.app/Contents/MacOS/Godot` on macOS, `godot.exe` on Windows).

---

## Controls

| Action | Keyboard | Mouse / Touch |
|--------|----------|---------------|
| Move | WASD / Arrow keys | — |
| Shoot | Space | Left click / tap |
| Shield ability | 1 or Q | HUD button |
| Heal ability | 2 or E | HUD button |
| Multi-shot ability | 3 or R | HUD button |
| Pause | Esc or P | HUD pause button |

---

## Gameplay loop

- The cat floats (no gravity) and moves in 4 directions to dodge.
- Fire rockets toward the cursor/tap direction.
- Endless waves. A rest gap and "Wave N" banner play between waves.
- Every **2 waves**: stat boost choice.
- Every **5 waves**: one-time ability (Shield, Heal, Multi-shot). Abilities stack.
- Every **10 waves**: boss wave. The ability choice comes before the boss.
- New enemy types unlock only after boss waves:
  - **Shooter** from wave 11 (ranged, fragile, high damage)
  - **Tank** from wave 21 (slow, high HP)
  - **Walker** and **Boss** from the start

---

## Project layout

```
project.godot              # Godot settings, input map, autoloads
icon.svg
scenes/
  main/game.tscn           # gameplay scene
  player/cat_player.tscn
  enemies/                 # walker, shooter, tank, boss
  weapons/                 # rocket, enemy_bullet
  levels/arena.tscn        # arena walls / spawn bounds
  ui/                      # main menu, HUD, pause, game over, upgrades, wave banner
scripts/
  autoloads/               # game_manager, wave_manager, scene_manager
  utils/                   # constants, enemy_types, helpers
  player/ enemies/ weapons/ levels/ main/ ui/
tests/
  smoke_test.gd/.tscn      # headless validation
docs/                      # design docs (LOCAL ONLY, gitignored)
```

### Key files

| File | Purpose |
|------|---------|
| `scripts/utils/constants.gd` | All tuning values (autoload `Constants`) |
| `scripts/utils/enemy_types.gd` | Enemy registry: min wave, weight, count ramps |
| `scripts/autoloads/game_manager.gd` | HP, score, wave counter, upgrades, abilities, pause |
| `scripts/autoloads/wave_manager.gd` | Wave composition, spawning, scaling |
| `scripts/autoloads/scene_manager.gd` | Scene transitions |
| `scripts/main/game.gd` | Wave / upgrade / rest orchestration |
| `scripts/player/cat_player.gd` | Movement + shooting |
| `scripts/enemies/enemy_base.gd` | Shared enemy behavior, collision, health bars |
| `tests/smoke_test.gd` | Headless checks |

### Autoloads

`Constants`, `GameManager`, `WaveManager`, `SceneManager`.

---

## Conventions

- **All tuning numbers live in `constants.gd`** — don't hardcode stats in scenes.
- **Enemy stats** are set from `Constants` in each enemy's `_init()`. Scene files must not override them.
- **Adding an enemy type** = new scene + script extending `EnemyBase`, plus one `EnemyTypes.TYPES` entry (with `min_wave`, `weight`, count ramp). `WaveManager` and `Arena` pick it up automatically.
- `scenes/` and `scripts/` mirror each other by domain.
- No audio for the MVP.
- Never edit `.godot/` — it is generated.
- `docs/` is intentionally gitignored and local-only.

---

## For AI assistants

Read **`AGENTS.md`** first — it has the rules, validation commands, and architecture map an agent needs to make safe changes.

Detailed design docs are in `docs/` (local-only):

- `docs/PROJECT_GUIDELINES.md` — living guidelines, conventions, build/run, changelog
- `docs/mvp_design.md` — MVP design
- `docs/build_plan.md` — phased build plan

---

## Moving this project (new machine or tool)

1. **Copy the whole folder**, including `docs/` and `.git/`. `docs/` is gitignored, so a `git clone` alone would omit the design docs.
2. **Delete `.godot/`** on the destination before opening the project. It is a generated cache and is intentionally not tracked; Godot recreates it.
3. Open `project.godot` in Godot 4.7.x (or run `godot --path .`).
4. Run the smoke test to confirm the move worked: `godot --headless --path . res://tests/smoke_test.tscn`.

If you must transfer via git only, commit or additionally archive `docs/` first (or use `git bundle create rockat-defense.bundle --all`).
