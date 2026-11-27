## Central registry of enemy types.
##
## To add a new enemy:
##   1. Create its scene (e.g. scenes/enemies/spinner.tscn) with a script that
##      extends EnemyBase and defines `_behavior()`.
##   2. Add one entry to TYPES below with its scene path, first wave and weight.
## That's it — the WaveManager and Arena pick it up automatically.
class_name EnemyTypes
extends RefCounted

const BOSS := "boss"
const BOSS_SCENE := "res://scenes/enemies/boss.tscn"

## key -> { scene, min_wave, weight }
## `weight` is relative spawn frequency once unlocked; `min_wave` gates first appearance.
##
## Rule: a new enemy type is introduced only AFTER a boss wave.
## Boss waves are every 10 waves, so:
##   walkers      -> from wave 1
##   shooters     -> after the wave 10 boss  (wave 11+)
##   tanks        -> after the wave 20 boss  (wave 21+)
##   (future)     -> after the wave 30 boss  (wave 31+), etc.
const TYPES := {
	"walker": {"scene": "res://scenes/enemies/walker.tscn", "min_wave": 1, "weight": 6.0},
	"shooter": {"scene": "res://scenes/enemies/shooter.tscn", "min_wave": 11, "weight": 3.0},
	"tank": {"scene": "res://scenes/enemies/tank.tscn", "min_wave": 21, "weight": 2.0},
	# Add future enemy types here, e.g.:
	# "spinner": {"scene": "res://scenes/enemies/spinner.tscn", "min_wave": 31, "weight": 2.0},
}


## Scene path for a type id, or "" if unknown.
static func scene_path(type_id: String) -> String:
	if type_id == BOSS:
		return BOSS_SCENE
	if TYPES.has(type_id):
		return TYPES[type_id]["scene"]
	return ""


## All non-boss types that may appear on the given wave.
static func available_types(wave_number: int) -> Array[String]:
	var out: Array[String] = []
	for type_id in TYPES:
		if wave_number >= int(TYPES[type_id]["min_wave"]):
			out.append(type_id)
	return out


## Weighted random pick among the types available on this wave.
static func pick_weighted(wave_number: int) -> String:
	var types := available_types(wave_number)
	if types.is_empty():
		return "walker"

	var total := 0.0
	for type_id in types:
		total += float(TYPES[type_id]["weight"])

	var roll := randf() * total
	for type_id in types:
		roll -= float(TYPES[type_id]["weight"])
		if roll <= 0.0:
			return type_id
	return types.back()
