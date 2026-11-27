## End-of-run screen. Shows the reached wave and final score.
extends CanvasLayer

@onready var wave_label: Label = $WaveLabel
@onready var score_label: Label = $ScoreLabel


func _ready() -> void:
	hide()
	$RestartButton.pressed.connect(_on_restart)
	$MenuButton.pressed.connect(_on_menu)
	GameManager.game_over.connect(_on_game_over)


func _on_game_over() -> void:
	wave_label.text = "You reached Wave %d" % GameManager.current_wave
	score_label.text = "Score: %d" % GameManager.score
	show()


func _on_restart() -> void:
	SceneManager.restart_game()


func _on_menu() -> void:
	SceneManager.go_to_main_menu()
