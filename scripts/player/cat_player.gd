## The player-controlled cat. Floats in 4 directions and fires rockets
## toward the mouse / touch point. Damage, health and abilities are owned
## by the GameManager singleton.
extends CharacterBody2D

@export var rocket_scene: PackedScene

@onready var visual: Node2D = $Visual
@onready var shield_bubble: Node2D = $ShieldBubble

var _shoot_cooldown: float = 0.0
var _facing: Vector2 = Vector2.RIGHT


func _ready() -> void:
	add_to_group("player")
	shield_bubble.visible = false
	GameManager.state_changed.connect(_on_state_changed)


func _physics_process(delta: float) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		velocity = Vector2.ZERO
		return

	_handle_movement()
	_handle_shooting(delta)
	_handle_shield_visual()


func _handle_movement() -> void:
	var dir := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if dir.length() > 1.0:
		dir = dir.normalized()
	velocity = dir * Constants.PLAYER_SPEED
	move_and_slide()
	global_position = Helpers.clamp_to_screen(global_position, Constants.PLAYER_RADIUS)


func _handle_shooting(delta: float) -> void:
	_shoot_cooldown = maxf(0.0, _shoot_cooldown - delta)
	if _shoot_cooldown > 0.0:
		return
	if not Input.is_action_pressed("shoot"):
		return

	_fire()
	_shoot_cooldown = Constants.PLAYER_FIRE_RATE


func _fire() -> void:
	var aim := _get_aim_direction()
	_facing = aim
	visual.rotation = aim.angle()

	if GameManager.consume_multishot():
		_fire_spread(aim)
	else:
		_spawn_rocket(aim)


func _fire_spread(aim: Vector2) -> void:
	var count: int = Constants.MULTISHOT_COUNT
	var spread: float = Constants.MULTISHOT_SPREAD_DEG
	var start := -spread * (count - 1) * 0.5
	for i in count:
		var angle := start + spread * i
		_spawn_rocket(aim.rotated(deg_to_rad(angle)))


func _spawn_rocket(direction: Vector2) -> void:
	if rocket_scene == null:
		push_warning("CatPlayer: rocket_scene is not assigned")
		return
	var rocket := rocket_scene.instantiate()
	rocket.global_position = global_position + direction * (Constants.PLAYER_RADIUS + 6.0)
	rocket.direction = direction
	rocket.speed = GameManager.get_rocket_speed()
	rocket.damage = GameManager.get_rocket_damage()
	get_tree().current_scene.add_child(rocket)


func _get_aim_direction() -> Vector2:
	var target := get_global_mouse_position()
	var dir := target - global_position
	if dir.length_squared() < 4.0:
		return _facing
	return dir.normalized()


func _handle_shield_visual() -> void:
	shield_bubble.visible = GameManager.invulnerable_time > 0.0


func _on_state_changed(_state: int) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		velocity = Vector2.ZERO
