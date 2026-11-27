## Handles scene transitions and game restart flow.
extends Node

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const GAME := "res://scenes/main/game.tscn"


func go_to_main_menu() -> void:
	GameManager.return_to_menu()
	get_tree().change_scene_to_file(MAIN_MENU)


func go_to_game() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(GAME)


## Reload the current gameplay scene from scratch.
func restart_game() -> void:
	get_tree().paused = false
	GameManager.start_game()
	get_tree().change_scene_to_file(GAME)
