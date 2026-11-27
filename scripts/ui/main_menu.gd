## Main menu. Starts a run or quits the game.
extends Control


func _ready() -> void:
	$PlayButton.pressed.connect(_on_play)
	$QuitButton.pressed.connect(_on_quit)


func _on_play() -> void:
	SceneManager.go_to_game()


func _on_quit() -> void:
	get_tree().quit()
