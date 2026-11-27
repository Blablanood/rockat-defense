## Wave orchestration singleton.
## Decides what spawns each wave, paces the spawns, and tracks how many
## enemies remain. The Game scene listens to `spawn_requested` to instantiate,
## and reports deaths through `notify_enemy_removed()`.
##
## Upgrade / boss selection flow lives in the Game scene; this node only
## handles the actual wave content once told to `start_wave(n)`.
extends Node

signal wave_started(wave_number: int)
signal wave_completed(wave_number: int)
signal spawn_requested(enemy_type: String, spawn_position: Vector2)

var current_wave: int = 0
var enemies_alive: int = 0
var is_wave_active: bool = false

var _spawning: bool = false
var _run_id: int = 0


func reset() -> void:
	_run_id += 1
	current_wave = 0
	enemies_alive = 0
	is_wave_active = false
	_spawning = false


func start_wave(wave_number: int) -> void:
	_run_id += 1
	var run_id := _run_id
	current_wave = wave_number
	enemies_alive = 0
	is_wave_active = true
	_spawning = true
	GameManager.set_wave(wave_number)
	wave_started.emit(wave_number)

	var composition := _build_composition(wave_number)
	var spawn_delay := maxf(0.18, 0.5 - wave_number * 0.02)
	var index := 0
	for enemy_type in composition:
		await get_tree().create_timer(spawn_delay).timeout
		if run_id != _run_id or not is_wave_active:
			return
		_spawn_one(enemy_type, wave_number)
		index += 1

	_spawning = false
	_check_completion()


func stop() -> void:
	_run_id += 1
	is_wave_active = false
	_spawning = false
	enemies_alive = 0


# ---------------------------------------------------------------- spawning
func _spawn_one(enemy_type: String, wave_number: int) -> void:
	var pos := Vector2(Constants.ENEMY_SPAWN_X, Helpers.random_spawn_y())
	if enemy_type == "boss":
		pos.y = Constants.SCREEN_HEIGHT * 0.5
	enemies_alive += 1
	spawn_requested.emit(enemy_type, pos)
	# Wave number is read by the arena when instancing for stat scaling.


func notify_enemy_removed() -> void:
	enemies_alive = maxi(0, enemies_alive - 1)
	_check_completion()


func _check_completion() -> void:
	if not is_wave_active or _spawning:
		return
	if enemies_alive <= 0:
		is_wave_active = false
		wave_completed.emit(current_wave)


# ---------------------------------------------------------------- composition
## Returns a flat list of enemy type ids for the given wave.
## Special types spawn a tuned count per wave; walkers fill the remainder
## up to the wave's total. Boss waves are a boss plus a few walker escorts.
func _build_composition(wave_number: int) -> Array[String]:
	var result: Array[String] = []

	if wave_number % Constants.BOSS_WAVE_INTERVAL == 0:
		result.append(EnemyTypes.BOSS)
		var escorts := 2 + int(wave_number / 10)
		for i in escorts:
			result.append(EnemyTypes.FILLER)
		return result

	var total := clampi(
		int(round(Constants.WAVE_BASE_ENEMIES + wave_number * Constants.WAVE_ENEMY_GROWTH)),
		3,
		Constants.WAVE_MAX_ENEMIES
	)

	var special_count := 0
	for type_id in EnemyTypes.TYPES:
		var count := EnemyTypes.count_for(type_id, wave_number)
		for i in count:
			result.append(type_id)
			special_count += 1

	var walkers := maxi(1, total - special_count)
	for i in walkers:
		result.append(EnemyTypes.FILLER)

	result.shuffle()
	return result


# ---------------------------------------------------------------- scaling
## Stat multipliers applied to enemies spawned on this wave.
func get_hp_multiplier(wave_number: int) -> float:
	return 1.0 + wave_number * Constants.ENEMY_HP_GROWTH


func get_speed_multiplier(wave_number: int) -> float:
	return 1.0 + wave_number * Constants.ENEMY_SPEED_GROWTH
