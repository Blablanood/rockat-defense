## Slow, high-health melee enemy. Just lumbers toward the player.
class_name TankEnemy
extends EnemyBase


func _behavior(_delta: float, player: Node2D) -> void:
	var dir := (player.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
