## Shared base for all enemies. Handles health, damage, death bookkeeping,
## and contact damage. Subclasses override `_behavior()` to define movement
## and attacks.
class_name EnemyBase
extends CharacterBody2D

signal died(enemy: EnemyBase)

@export var max_hp: int = 20
@export var speed: float = 90.0
@export var damage: int = 8
@export var score_value: int = 10

@export var contact_damage_enabled: bool = true
@export var contact_radius: float = 34.0
@export var contact_cooldown: float = 0.7

var current_hp: int = 0
var wave: int = 1

var _dead: bool = false
var _contact_cd: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	current_hp = max_hp
	_on_ready_setup()


## Called after `configure()`. Subclasses can use this for extra setup.
func _on_ready_setup() -> void:
	pass


## Apply wave scaling. Must be called before the node enters the tree.
func configure(p_wave: int) -> void:
	wave = p_wave
	max_hp = int(round(float(max_hp) * WaveManager.get_hp_multiplier(p_wave)))
	speed *= WaveManager.get_speed_multiplier(p_wave)
	current_hp = max_hp


func _physics_process(delta: float) -> void:
	if _dead:
		return
	if GameManager.state != GameManager.State.PLAYING:
		velocity = Vector2.ZERO
		return

	var player := get_player()
	if player == null:
		return

	_behavior(delta, player)

	if contact_damage_enabled:
		_check_contact(delta, player)

	if global_position.x < Constants.DESPAWN_X:
		_despawn()


# ---------------------------------------------------------------- overridable
func _behavior(_delta: float, _player: Node2D) -> void:
	pass


# ---------------------------------------------------------------- damage
func take_damage(amount: int) -> void:
	if _dead:
		return
	current_hp -= amount
	_flash()
	if current_hp <= 0:
		_die()


func _die() -> void:
	if _dead:
		return
	_dead = true
	died.emit(self)
	GameManager.add_score(score_value)
	WaveManager.notify_enemy_removed()
	queue_free()


func _despawn() -> void:
	if _dead:
		return
	_dead = true
	WaveManager.notify_enemy_removed()
	queue_free()


func _flash() -> void:
	modulate = Color(2.0, 2.0, 2.0, 1.0)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.08)


# ---------------------------------------------------------------- helpers
func _check_contact(delta: float, player: Node2D) -> void:
	_contact_cd = maxf(0.0, _contact_cd - delta)
	if _contact_cd > 0.0:
		return
	var reach := contact_radius + Constants.PLAYER_RADIUS
	if global_position.distance_to(player.global_position) <= reach:
		GameManager.take_damage(damage)
		_contact_cd = contact_cooldown


func get_player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func spawn_bullet(scene: PackedScene, direction: Vector2, bullet_damage: int) -> void:
	if scene == null:
		return
	var bullet := scene.instantiate()
	bullet.global_position = global_position
	bullet.direction = direction
	bullet.damage = bullet_damage
	get_tree().current_scene.add_child(bullet)
