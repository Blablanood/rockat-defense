## Central registry of enemy types and how many of each to spawn per wave.
##
## To add a new enemy:
##   1. Create its scene with a script extending EnemyBase (override `_behavior()`).
##   2. Add one entry to TYPES below.
## The WaveManager and Arena pick it up automatically.
##
## A new type is introduced only AFTER a boss wave. Its count ramps up slowly:
##   count = clamp(count_base + (wave - min_wave) / count_every, ..., count_max)
## so it starts at exactly `count_base` on its unlock wave.
class_name EnemyTypes
extends RefCounted

const BOSS := "boss"
const BOSS_SCENE := "res://scenes/enemies/boss.tscn"

## The filler type used to top each wave up to the target enemy count.
const FILLER := "walker"

## key -> { scene, min_wave, weight, count_base?, count_every?, count_max? }
## Types without count_* fields (walker) are pure filler.
const TYPES := {
	"walker": {
		"scene": "res://scenes/enemies/walker.tscn",
		"min_wave": 1,
		"weight": 6.0,
	},
	"shooter": {
		"scene": "res://scenes/enemies/shooter.tscn",
		"min_wave": 11,
		"weight": 1.0,
		"count_base": 1,     # exactly 1 on wave 11
		"count_every": 6,    # +1 shooter every 6 waves
		"count_max": 3,
	},
	"tank": {
		"scene": "res://scenes/enemies/tank.tscn",
		"min_wave": 21,
		"weight": 1.0,
		"count_base": 1,     # exactly 1 on wave 21
		"count_every": 10,   # +1 tank every 10 waves
		"count_max": 2,
	},
	# Future type example (after the wave 30 boss):
	# "spinner": {
	#     "scene": "res://scenes/enemies/spinner.tscn",
	#     "min_wave": 31, "weight": 1.0,
	#     "count_base": 1, "count_every": 8, "count_max": 2,
	# },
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


## How many of this type should spawn on the given wave (0 if locked or filler).
static func count_for(type_id: String, wave_number: int) -> int:
	if not TYPES.has(type_id):
		return 0
	var info: Dictionary = TYPES[type_id]
	if not info.has("count_base"):
		return 0
	if wave_number < int(info["min_wave"]):
		return 0
	var count_base := int(info["count_base"])
	var count_every := maxi(1, int(info.get("count_every", 1)))
	var count_max := int(info.get("count_max", count_base))
	var steps := int((wave_number - int(info["min_wave"])) / count_every)
	return mini(count_max, count_base + steps)


## Weighted random pick among the types available on this wave (for escorts etc.).
static func pick_weighted(wave_number: int) -> String:
	var types := available_types(wave_number)
	if types.is_empty():
		return FILLER

	var total := 0.0
	for type_id in types:
		total += float(TYPES[type_id]["weight"])

	var roll := randf() * total
	for type_id in types:
		roll -= float(TYPES[type_id]["weight"])
		if roll <= 0.0:
			return type_id
	return types.back()
