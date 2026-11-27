## Top-level gameplay scene. Drives the loop:
##   wave -> rest gap (banner) -> wave -> ... -> game over.
## Upgrade menus (stat/ability) appear before qualifying waves.
extends Node2D

@onready var upgrade_menu: CanvasLayer = $UpgradeMenu
@onready var wave_banner: CanvasLayer = $WaveBanner
@onready var rest_timer: Timer = $RestTimer

var _menu_mode: String = ""          # "stat" | "ability"
var _menu_for_wave: int = 0
var _pending_wave: int = 0


func _ready() -> void:
	WaveManager.reset()
	GameManager.start_game()

	WaveManager.wave_completed.connect(_on_wave_completed)
	GameManager.game_over.connect(_on_game_over)
	upgrade_menu.choice_made.connect(_on_upgrade_chosen)
	rest_timer.timeout.connect(_on_rest_finished)

	_advance_to_wave(1)


func _advance_to_wave(wave_number: int) -> void:
	GameManager.set_wave(wave_number)

	if wave_number % Constants.ABILITY_UNLOCK_INTERVAL == 0:
		_open_menu("ability", wave_number)
	elif wave_number % Constants.STAT_BOOST_INTERVAL == 0:
		_open_menu("stat", wave_number)
	else:
		_start_intermission(wave_number)


# ---------------------------------------------------------------- upgrades
func _open_menu(mode: String, wave_number: int) -> void:
	_menu_mode = mode
	_menu_for_wave = wave_number
	GameManager.input_locked = true
	get_tree().paused = true
	_clear_enemy_projectiles()

	if mode == "ability":
		upgrade_menu.show_ability_choices()
	else:
		upgrade_menu.show_stat_choices()


func _on_upgrade_chosen(key: String) -> void:
	get_tree().paused = false
	GameManager.input_locked = false

	if _menu_mode == "ability":
		GameManager.unlock_ability(key)
	else:
		GameManager.apply_stat_boost(key)

	_start_intermission(_menu_for_wave)


# ---------------------------------------------------------------- rest gap
func _start_intermission(wave_number: int) -> void:
	_pending_wave = wave_number
	_clear_enemy_projectiles()
	wave_banner.show_wave(wave_number, Constants.WAVE_INTERMISSION)
	rest_timer.start(Constants.WAVE_INTERMISSION)


func _on_rest_finished() -> void:
	if GameManager.state != GameManager.State.PLAYING:
		return
	_begin_wave(_pending_wave)


func _begin_wave(wave_number: int) -> void:
	WaveManager.start_wave(wave_number)


# ---------------------------------------------------------------- events
func _on_wave_completed(wave_number: int) -> void:
	_advance_to_wave(wave_number + 1)


func _on_game_over() -> void:
	rest_timer.stop()
	WaveManager.stop()
	wave_banner.hide()


func _clear_enemy_projectiles() -> void:
	for bullet in get_tree().get_nodes_in_group("enemy_projectiles"):
		bullet.queue_free()
