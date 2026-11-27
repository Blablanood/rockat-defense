## Central game state singleton.
## Owns HP, score, wave number, stat boosts and ability inventory.
## UI and gameplay read from here and react to its signals.
extends Node

enum State { MENU, PLAYING, PAUSED, GAME_OVER }

# --- Signals ---
signal state_changed(new_state: State)
signal health_changed(current: int, max_hp: int)
signal score_changed(new_score: int)
signal wave_changed(wave_number: int)
signal abilities_changed(abilities: Dictionary)
signal game_over

# --- State ---
var state: State = State.MENU

# --- Player stats ---
var max_hp: int = Constants.PLAYER_MAX_HP
var current_hp: int = Constants.PLAYER_MAX_HP
var score: int = 0
var current_wave: int = 0

# --- Boost tracking ---
var damage_boosts: int = 0
var hp_boosts: int = 0
var rocket_speed_boosts: int = 0

# --- Abilities: name -> charges ---
var abilities: Dictionary = {}

# --- Transient combat state ---
var invulnerable_time: float = 0.0
var multishot_charges: int = 0

# --- UI / flow ---
var input_locked: bool = false  # true while upgrade menus are open


func _ready() -> void:
	# Keep processing even when the tree is paused so pause input and
	# timers keep working.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if input_locked:
		return
	if event.is_action_pressed("pause"):
		if state == State.PLAYING:
			set_paused(true)
		elif state == State.PAUSED:
			set_paused(false)



func _process(delta: float) -> void:
	if invulnerable_time > 0.0:
		invulnerable_time = maxf(0.0, invulnerable_time - delta)


# ---------------------------------------------------------------- lifecycle
func reset_run() -> void:
	max_hp = Constants.PLAYER_MAX_HP
	current_hp = max_hp
	score = 0
	current_wave = 0
	damage_boosts = 0
	hp_boosts = 0
	rocket_speed_boosts = 0
	abilities = {"shield": 0, "heal": 0, "multishot": 0}
	invulnerable_time = 0.0
	multishot_charges = 0
	health_changed.emit(current_hp, max_hp)
	score_changed.emit(score)
	wave_changed.emit(current_wave)
	abilities_changed.emit(abilities)


func start_game() -> void:
	reset_run()
	_set_state(State.PLAYING)


func set_paused(paused: bool) -> void:
	if state != State.PLAYING and state != State.PAUSED:
		return
	_set_state(State.PAUSED if paused else State.PLAYING)
	get_tree().paused = paused


func end_game() -> void:
	if state == State.GAME_OVER:
		return
	_set_state(State.GAME_OVER)
	get_tree().paused = true
	game_over.emit()


## Return to the main-menu state and clear the run.
func return_to_menu() -> void:
	get_tree().paused = false
	_set_state(State.MENU)
	reset_run()


func _set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(state)


# ---------------------------------------------------------------- combat
func take_damage(amount: int) -> void:
	if state != State.PLAYING:
		return
	if invulnerable_time > 0.0 or amount <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	invulnerable_time = Constants.PLAYER_HIT_INVULN
	health_changed.emit(current_hp, max_hp)
	if current_hp <= 0:
		end_game()


func heal(amount: int) -> void:
	current_hp = mini(max_hp, current_hp + amount)
	health_changed.emit(current_hp, max_hp)


func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)


func set_wave(wave_number: int) -> void:
	current_wave = wave_number
	wave_changed.emit(current_wave)


# ---------------------------------------------------------------- stat boosts
func apply_stat_boost(key: String) -> void:
	match key:
		"damage":
			damage_boosts += 1
		"max_hp":
			hp_boosts += 1
			max_hp = Constants.PLAYER_MAX_HP + hp_boosts * 20
			current_hp = mini(current_hp + 20, max_hp)
		"rocket_speed":
			rocket_speed_boosts += 1
		_:
			push_warning("Unknown stat boost: %s" % key)
	health_changed.emit(current_hp, max_hp)


func get_rocket_damage() -> int:
	return int(round(Constants.PLAYER_START_DAMAGE * (1.0 + 0.25 * damage_boosts)))


func get_rocket_speed() -> float:
	return Constants.ROCKET_SPEED * (1.0 + 0.2 * rocket_speed_boosts)


# ---------------------------------------------------------------- abilities
func unlock_ability(key: String) -> void:
	abilities[key] = int(abilities.get(key, 0)) + 1
	abilities_changed.emit(abilities)


func has_ability(key: String) -> bool:
	return int(abilities.get(key, 0)) > 0


func use_ability(key: String) -> bool:
	if not has_ability(key):
		return false
	abilities[key] = int(abilities[key]) - 1
	abilities_changed.emit(abilities)

	match key:
		"shield":
			invulnerable_time = Constants.SHIELD_DURATION
		"heal":
			heal(Constants.HEAL_AMOUNT)
		"multishot":
			multishot_charges += Constants.MULTISHOT_CHARGES
	return true


## Consume one multi-shot charge. Returns true if the shot should be spread.
func consume_multishot() -> bool:
	if multishot_charges > 0:
		multishot_charges -= 1
		return true
	return false
