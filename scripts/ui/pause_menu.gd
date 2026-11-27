## Pause overlay. Visibility follows the GameManager state.
extends CanvasLayer


func _ready() -> void:
	hide()
	$ResumeButton.pressed.connect(_on_resume)
	$MenuButton.pressed.connect(_on_menu)
	GameManager.state_changed.connect(_on_state_changed)


func _on_state_changed(state: int) -> void:
	visible = state == GameManager.State.PAUSED


func _on_resume() -> void:
	GameManager.set_paused(false)


func _on_menu() -> void:
	SceneManager.go_to_main_menu()
