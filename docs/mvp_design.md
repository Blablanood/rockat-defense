# MVP Design Plan — Rocket Cat Defense

> **Status:** Draft (planning phase)
> **Created:** 2026-11-27
> **Engine:** Godot 4.x | GDScript | 2D

---

## 1. Game Overview

**Title:** Rocket Cat Defense (working title)
**Genre:** Stationary shooter / endless wave survival
**Art Style:** Cute, cozy, cartoonish
**Platforms:** PC (Windows/Mac/Linux), Web (HTML5), Mobile (iOS/Android)

**Core Loop:**
Player controls a floating cat on the left side of the screen, armed with a rocket launcher. Enemies approach from the right in waves. The cat shoots rockets to destroy enemies while dodging their attacks by moving up/down/left/right. Survive as long as possible. Between waves, choose stat upgrades and unlock abilities.

**Defense Target:** The cat defends a simple house (visual for MVP; house variants per scenario planned for future).

---

## 2. MVP Scope

### ✅ In MVP
- 1 playable cat (no skin switching)
- 1 weapon (rocket launcher)
- 3 enemy types + boss (wave 10)
- Endless wave survival
- Stat boosts every 2 waves
- 3 abilities (unlock every 5 waves, one-time use, stackable)
- Standard HUD
- Game over → restart from wave 1
- Cross-platform (PC/Web/Mobile)

### ❌ Out of MVP (Future)
- Multiple cat skins
- Additional weapons
- Campaign mode
- Audio/SFX/music
- Combo system
- Lives system
- More enemy types
- House HP / destruction
- Scenario-based house variants

---

## 3. Player

### Movement
- **Type:** 4-directional floating (no gravity, no jumping)
- **Controls:** Up/Down/Left/Right (keyboard arrows/WASD, touch drag, gamepad stick)
- **Purpose:** Dodge incoming attacks and position for shooting

### Weapon (Starting — Rocket Launcher)
- **Type:** Directional shooting (tap to shoot in a direction)
- **Projectile:** Rocket (travels in straight line, explodes on hit)
- **Fire rate:** Base rate, upgradeable
- **Damage:** Base damage, upgradeable

### Health
- **HP bar** displayed in HUD
- **Game over** when HP reaches 0 → restart from wave 1

### Abilities (3 total, one-time use, stackable/unlimited)
| Ability | Description | Unlock Wave |
|---------|-------------|-------------|
| **Shield** | Temporary damage absorption bubble | Wave 5 |
| **Heal** | Restore health (limited use per unlock) | Wave 10* |
| **Multi-shot** | Fire multiple rockets at once | Wave 15 |

> *If ability unlock wave coincides with boss wave (wave 10), player chooses ability FIRST, then fights boss.

**Stacking Rule:** Abilities are one-time use. Each unlock grants 1 use. Player can hold unlimited unused abilities and use them one at a time.

---

## 4. Enemies

### Enemy Types (3)

| Type | Behavior | HP | Speed | Attack |
|------|----------|----|-------|--------|
| **Walker** | Moves toward player, damages on contact | Low | Medium | Contact damage |
| **Shooter** | Stops at mid-range, fires projectiles at player | Medium | Low | Ranged projectiles |
| **Tank** | Slow, high HP, damages on contact | High | Slow | Contact damage |

### Boss (Wave 10)
- Special enemy with unique attack pattern
- Spawns at wave 10 (and every 10 waves after: 20, 30, ...)
- If wave 10 is also an ability unlock wave, player picks ability first

### Spawning
- Enemies spawn from the right side of the screen
- Spawn rate and count increase with wave number
- Difficulty scales: more enemies, faster, higher HP per wave

---

## 5. Progression System

### Wave Structure
- **Endless survival** — no fixed end
- Wave counter increments after all enemies in a wave are defeated

### Stat Boosts (Every 2 Waves)
Player chooses 1 of 3 options:
| Stat Boost | Effect |
|------------|--------|
| **Damage** | Rocket damage increase |
| **Max HP** | Increase max health (also heals to new max) |
| **Rocket Speed** | Faster projectile travel speed |

### Ability Unlocks (Every 5 Waves)
Player chooses 1 ability from available pool:
- Wave 5: First ability unlock
- Wave 10: Second ability unlock (+ boss fight after)
- Wave 15: Third ability unlock
- Wave 20+: Repeat/stack (random or player choice of already-unlocked abilities for extra uses)

### Difficulty Scaling
- More enemies per wave
- Faster enemy movement
- Higher enemy HP
- More shooters/tanks mixed in
- Boss every 10 waves (stronger each time)

---

## 6. HUD / UI (Standard)

| Element | Description |
|---------|-------------|
| Health bar | Player HP (top-left or bottom) |
| Wave counter | Current wave number |
| Score | Points earned (kills, survival time) |
| Upgrade prompt | Appears between waves for stat boost / ability choice |
| Pause menu | Pause/resume/quit |

---

## 7. Audio
- **MVP:** No audio (silent)
- Future: SFX for shooting, explosions, hits, UI; background music

---

## 8. Project Structure (Godot)

```
project/
├── project.godot
├── icon.svg
├── PROJECT_GUIDELINES.md
├── scenes/
│   ├── main/
│   │   ├── main_menu.tscn
│   │   └── game.tscn          # Main game scene
│   ├── player/
│   │   └── cat_player.tscn
│   ├── enemies/
│   │   ├── walker.tscn
│   │   ├── shooter.tscn
│   │   ├── tank.tscn
│   │   └── boss.tscn
│   ├── weapons/
│   │   └── rocket.tscn        # Rocket projectile
│   ├── levels/
│   │   └── arena.tscn         # Game arena (house in background)
│   ├── ui/
│   │   ├── hud.tscn
│   │   ├── upgrade_menu.tscn
│   │   └── game_over.tscn
│   └── effects/
│       └── explosion.tscn
├── scripts/
│   ├── autoloads/
│   │   ├── game_manager.gd
│   │   ├── wave_manager.gd
│   │   └── scene_manager.gd
│   ├── components/
│   │   ├── health.gd
│   │   └── movement.gd
│   └── utils/
│       └── constants.gd
├── assets/
│   ├── sprites/
│   │   ├── cat/
│   │   ├── enemies/
│   │   ├── weapons/
│   │   └── ui/
│   ├── audio/                 # (future)
│   └── tilesets/
├── resources/
│   ├── waves/
│   └── upgrades/
└── docs/
    └── mvp_design.md
```

---

## 9. Input Map (Actions)

| Action | Keys | Gamepad | Touch |
|--------|------|---------|-------|
| `move_up` | W / Arrow Up | Left Stick Up | Drag up |
| `move_down` | S / Arrow Down | Left Stick Down | Drag down |
| `move_left` | A / Arrow Left | Left Stick Left | Drag left |
| `move_right` | D / Arrow Right | Left Stick Right | Drag right |
| `shoot` | Mouse click / Space | RT / A button | Tap |
| `use_ability` | Q / E / 1-3 | LB/RB | Ability buttons |
| `pause` | Esc / P | Start | Pause button |

---

## 10. Collision Layers

| Layer | Name | Used By |
|-------|------|---------|
| 1 | Player | Cat |
| 2 | Enemies | Walker, Shooter, Tank, Boss |
| 3 | World | Arena walls, boundaries |
| 4 | Projectiles | Rockets, enemy bullets |
| 5 | Collectibles | (future: power-ups) |

---

## 11. Open Questions / To Decide Later
- [ ] Exact rocket speed, damage, fire rate values (tune during playtesting)
- [ ] Enemy spawn rates and wave composition formulas
- [ ] Score calculation (kills × multiplier? survival time?)
- [ ] Whether the house has any gameplay role in MVP or is purely visual
- [ ] Ability activation: auto or manual? (recommended: manual with buttons)
- [ ] Mobile touch controls layout

---

## 12. Next Steps
1. Switch to **Build mode**
2. Create Godot project + folder structure
3. Set up `project.godot`, input map, collision layers
4. Create autoloads (GameManager, WaveManager, SceneManager)
5. Build player scene (cat + movement + rocket launcher)
6. Build enemy scenes (walker, shooter, tank)
7. Build wave manager + spawning system
8. Build HUD + upgrade menu + game over screen
9. Playtest and tune
10. Export for PC/Web/Mobile

---

*This plan is a living document. Update as design evolves.*