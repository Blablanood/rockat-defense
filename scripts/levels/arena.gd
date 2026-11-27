## The playfield. Builds the cozy scene, holds the player, and instantiates
## enemies whenever the WaveManager asks for one.
##
## Enemy scenes are resolved through the EnemyTypes registry, so new enemy
## types only need an entry there — no changes to this file are required.
extends Node2D

var _scene_cache: Dictionary = {}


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
	if _scene_cache.has(enemy_type):
		return _scene_cache[enemy_type]

	var path := EnemyTypes.scene_path(enemy_type)
	if path == "":
		return null

	var packed := load(path) as PackedScene
	_scene_cache[enemy_type] = packed
	return packed
