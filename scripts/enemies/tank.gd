## Slow, high-health melee enemy. Just lumbers toward the player.
class_name TankEnemy
extends EnemyBase


func _init() -> void:
	max_hp = Constants.TANK_HP
	speed = Constants.TANK_SPEED
	damage = Constants.TANK_DAMAGE
	score_value = Constants.TANK_SCORE
	contact_radius = 42.0


func _behavior(_delta: float, player: Node2D) -> void:
	var dir := (player.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
