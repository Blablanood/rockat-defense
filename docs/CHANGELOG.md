# Changelog — Rockat Defense

All notable changes to this project. Format follows [Keep a Changelog](https://keepachangelog.com/).

---

## [Unreleased]

### Planned (Post-MVP)
- Real art: cat sprites/skins, enemy sprites, arena background, UI polish
- Platform work: gamepad support, touch controls, Web/Mobile export presets
- Content: more weapons/upgrades, additional enemy types after later bosses
- Meta: high score persistence, settings menu
- Audio (SFX, music)

---

## [1.0.1] - 2026-12-01

### Fixed
- Duplicate changelog entries cleaned up

---

## [1.0.0] - 2026-12-01 — MVP Complete

### Added
- Project renamed to **Rockat Defense**; Godot project name "Rockat Defense - Game Development"
- Project folder renamed from "Default Project" to "Rockat Defense - Game Development"
- `README.md` and `AGENTS.md` at root for tool-agnostic onboarding and AI handoff
- Planning docs moved to gitignored `docs/` folder

### Gameplay
- 2s rest gap between waves with animated centered "Wave N" banner
- Enemy overhead health bars
- Physical collision between enemies and player
- On-screen pause button (HUD, top-right)
- Rebalanced wave composition with slow per-type count ramps (wave size cap 12)
- New enemy types gated behind boss waves: Shooter from wave 11, Tank from wave 21

### Balance
- Walkers: one-shot at wave 1 (HP 8)
- Shooters: fragile (HP 6) but high bullet damage (14), fire rate 2.4s
- Tanks: reduced HP from 90 to 24, contact damage 20
- Boss: HP 200, contact damage 25, scales per tier
- Per-wave scaling: HP +7%, speed +3%

### Technical
- Data-driven enemy registry (`EnemyTypes`) for easy additions
- Smoke test: 50 checks passing
- Cleared leftover bullets during rest gap

---

## [0.9.0] - 2026-11-27

### Added
- MVP scaffold complete: menus, player, enemies, rockets, waves, upgrades, abilities, pause, game over, restart
- Autoloads: `Constants`, `GameManager`, `WaveManager`, `SceneManager`
- Player: 4-dir float movement, mouse/tap aim, rocket launcher
- Enemies: Walker, Shooter, Tank, Boss (spawns every 10 waves)
- Arena with cozy house background and enemy instancing
- HUD: health, wave, score, ability buttons
- Upgrade flow: stat boost every 2 waves, ability every 5 waves
- Abilities: Shield, Heal, Multi-shot (one-time use, stackable)
- Pause menu, game over screen, main menu, restart

### Technical
- Project settings, input map, collision layers configured
- `Constants`, `Helpers` utilities
- Smoke test: 42 checks

---

## [0.8.0] - 2026-11-27

### Balance
- Slower shooter fire rate (2.4s)
- New enemy types now gate behind boss waves
- Smoke test: 41 checks

---

## [0.7.0] - 2026-11-27

### Added
- 2s rest gap between waves with animated "Wave N" banner
- Cleared leftover bullets during rest
- Smoke test: 42 checks

---

## [0.6.0] - 2026-11-27

### Added
- Enemy overhead health bars
- Physical collision (enemy-enemy, enemy-player)
- Rebalanced wave composition with count ramps
- Smoke test: 50 checks

---

## [0.5.0] - 2026-11-27

### Balance
- Rebalanced enemies: walkers one-shot early, shooters fragile/high-damage, tanks reduced
- Added `EnemyTypes` registry (§20 in guidelines)
- On-screen pause button
- Smoke test: 38 checks

---

## [0.4.0] - 2026-11-27

### Added
- Guideline Maintenance rule (AI may update guidelines)
- Living document note
- Smoke test: 38 checks

---

## [0.3.0] - 2026-11-27

### Added
- Game-specific notes: cat character, rocket launcher, wave defense, cute/cozy art, cross-platform
- Build & Run section in guidelines
- Build Status section in guidelines

---

## [0.2.0] - 2026-11-27

### Added
- Initial project guidelines created
- Project structure, naming conventions, scripting rules, input, physics, assets, autoloads, version control, performance, UI, save system, testing, documentation

---

## [0.1.0] - 2026-11-27

### Added
- Project initialized
- MVP design plan created
- Detailed build plan created (12 phases)
- Initial guidelines created

---

*For detailed technical changes, see git history. For design evolution, see `docs/DESIGN.md`.*