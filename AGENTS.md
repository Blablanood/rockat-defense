# AGENTS.md — instructions for AI coding agents

This file is the entry point for any AI assistant working on **Rockat Defense**. Read it before changing code, then consult `README.md` and `docs/PROJECT_GUIDELINES.md` as needed.

## Project in one paragraph

Rockat Defense is a 2D endless wave-defense shooter made in **Godot 4.7.x** with **GDScript**. The player is a floating cat that fires rockets, defending a house from waves of enemies. It is a playable MVP with placeholder art and no audio. Target platforms: PC, Web, Mobile.

## Non-negotiables

- **Engine:** Godot 4.7.x, GDScript only, 2D only, GL Compatibility renderer. Do not introduce C#, 3D, or new plugins without being asked.
- **Tuning:** every balance number belongs in `scripts/utils/constants.gd` (autoload `Constants`). Do not hardcode stats in scenes or scripts.
- **Enemy stats:** each enemy script sets its stats from `Constants` in `_init()`. Scene files must **not** override those values.
- **New enemy types:** create a scene + script extending `scripts/enemies/enemy_base.gd`, then add one entry to `EnemyTypes.TYPES` in `scripts/utils/enemy_types.gd` with `min_wave`, `weight`, and count-ramp fields. `WaveManager` and `Arena` discover it automatically.
- **No audio** in the MVP. Don't add sound assets or `AudioStreamPlayer`s unless asked.
- **Generated files:** never edit `.godot/`. Never commit it (already gitignored).
- **Local-only docs:** `docs/` is gitignored by design. Do not add it to git or delete it during cleanup.
- **Style:** match the surrounding GDScript style, keep `scenes/` and `scripts/` mirrored by domain, and keep changes small and focused.

## Validation (required before declaring a task done)

```bash
# 1. Import / parse check — must show no errors
godot --headless --editor --quit --path .

# 2. Smoke test — must print 0 failed and exit 0
godot --headless --path . res://tests/smoke_test.tscn
# Expected: SMOKE TEST: 50 passed, 0 failed
```

If you add or change functionality, extend `tests/smoke_test.gd` so the new behavior is covered, then update the expected count in `README.md` and `docs/PROJECT_GUIDELINES.md`.

## Architecture map

| Area | Files |
|------|-------|
| Settings / input / autoloads | `project.godot` |
| Global tuning | `scripts/utils/constants.gd` |
| Enemy registry | `scripts/utils/enemy_types.gd` |
| Game state (HP, score, waves, upgrades, abilities, pause) | `scripts/autoloads/game_manager.gd` |
| Wave composition / spawning / scaling | `scripts/autoloads/wave_manager.gd` |
| Scene transitions | `scripts/autoloads/scene_manager.gd` |
| Gameplay orchestration | `scripts/main/game.gd` |
| Player movement / shooting | `scripts/player/cat_player.gd` |
| Enemy base behavior / health bars | `scripts/enemies/enemy_base.gd` |
| Arena bounds / spawning | `scripts/levels/arena.gd`, `scenes/levels/arena.tscn` |
| UI | `scenes/ui/*.tscn`, `scripts/ui/*.gd` |
| Tests | `tests/smoke_test.gd` |

Autoloads: `Constants`, `GameManager`, `WaveManager`, `SceneManager`.

## Current state

- MVP scaffold complete: menus, player, enemies (walker/shooter/tank/boss), rockets, waves, upgrades, abilities, pause, game over, restart.
- Balance pass done; new enemy types gated behind boss waves (shooter 11+, tank 21+).
- Rest gap + animated wave banner, enemy health bars, enemy/player collision.
- Smoke test: 50 checks, all passing.
- Renamed to **Rockat Defense**; Godot project name is **"Rockat Defense - Game Development"**.

## Likely next steps (confirm with the user first)

- Art pass: cat sprites/skins, enemy sprites, arena background, UI polish.
- Platform work: gamepad, touch controls, Web/Mobile export presets.
- Content: more weapons/upgrades, additional enemy types after later bosses.
- Meta: high score persistence, settings menu.
- Audio (post-MVP, only when requested).

## Commit style

Short imperative subject with a bracketed tag, e.g.:

- `[feat] add shield ability`
- `[fix] stop rockets colliding with dead enemies`
- `[balance] slow shooter fire rate`
- `[docs] add onboarding README and AGENTS.md`

Run the validation commands above before committing.
