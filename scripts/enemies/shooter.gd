## Ranged enemy. Approaches until it reaches a preferred distance, then
## stops and fires projectiles at the player.
class_name ShooterEnemy
extends EnemyBase

@export var preferred_distance: float = Constants.SHOOTER_PREFERRED_DISTANCE
@export var fire_rate: float = Constants.SHOOTER_FIRE_RATE
@export var enemy_bullet_scene: PackedScene

var _shoot_timer: float = 0.0


func _init() -> void:
	max_hp = Constants.SHOOTER_HP
	speed = Constants.SHOOTER_SPEED
	damage = Constants.SHOOTER_DAMAGE
	score_value = Constants.SHOOTER_SCORE
	contact_damage_enabled = false
	preferred_distance = Constants.SHOOTER_PREFERRED_DISTANCE
	fire_rate = Constants.SHOOTER_FIRE_RATE


func _on_ready_setup() -> void:
	_shoot_timer = randf_range(0.4, fire_rate)


func _behavior(delta: float, player: Node2D) -> void:
	var to_player := player.global_position - global_position
	var dist := to_player.length()

	if dist > preferred_distance:
		velocity = to_player.normalized() * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	_shoot_timer = maxf(0.0, _shoot_timer - delta)
	if _shoot_timer <= 0.0 and dist < 1100.0:
		_shoot(player)
		_shoot_timer = fire_rate


func _shoot(player: Node2D) -> void:
	var dir := (player.global_position - global_position).normalized()
	spawn_bullet(enemy_bullet_scene, dir, Constants.ENEMY_BULLET_DAMAGE)
