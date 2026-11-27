## Top-level gameplay scene. Drives the loop:
##   wave -> (upgrade choice?) -> wave -> ... -> game over.
extends Node2D

@onready var upgrade_menu: CanvasLayer = $UpgradeMenu

var _menu_mode: String = ""          # "stat" | "ability"
var _menu_for_wave: int = 0


func _ready() -> void:
	WaveManager.reset()
	GameManager.start_game()

	WaveManager.wave_completed.connect(_on_wave_completed)
	GameManager.game_over.connect(_on_game_over)
	upgrade_menu.choice_made.connect(_on_upgrade_chosen)

	_advance_to_wave(1)


func _advance_to_wave(wave_number: int) -> void:
	GameManager.set_wave(wave_number)

	if wave_number % Constants.ABILITY_UNLOCK_INTERVAL == 0:
		_open_menu("ability", wave_number)
	elif wave_number % Constants.STAT_BOOST_INTERVAL == 0:
		_open_menu("stat", wave_number)
	else:
		_begin_wave(wave_number)


func _open_menu(mode: String, wave_number: int) -> void:
	_menu_mode = mode
	_menu_for_wave = wave_number
	GameManager.input_locked = true
	get_tree().paused = true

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

	_begin_wave(_menu_for_wave)


func _begin_wave(wave_number: int) -> void:
	WaveManager.start_wave(wave_number)


func _on_wave_completed(wave_number: int) -> void:
	_advance_to_wave(wave_number + 1)


func _on_game_over() -> void:
	WaveManager.stop()
