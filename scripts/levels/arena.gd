## The playfield. Builds the cozy scene, holds the player, and instantiates
## enemies whenever the WaveManager asks for one.
extends Node2D

@export var walker_scene: PackedScene
@export var shooter_scene: PackedScene
@export var tank_scene: PackedScene
@export var boss_scene: PackedScene


func _ready() -> void:
	WaveManager.spawn_requested.connect(_on_spawn_requested)


func _on_spawn_requested(enemy_type: String, spawn_position: Vector2) -> void:
	var scene := _scene_for(enemy_type)
	if scene == null:
		push_warning("Arena: no scene registered for enemy type '%s'" % enemy_type)
		WaveManager.notify_enemy_removed()
		return

	var enemy := scene.instantiate()
	enemy.global_position = spawn_position
	enemy.configure(WaveManager.current_wave)
	add_child(enemy)


func _scene_for(enemy_type: String) -> PackedScene:
	match enemy_type:
		"walker":
			return walker_scene
		"shooter":
			return shooter_scene
		"tank":
			return tank_scene
		"boss":
			return boss_scene
		_:
			return null
