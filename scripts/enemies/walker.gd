## Basic melee enemy. Walks straight at the player.
class_name WalkerEnemy
extends EnemyBase


func _behavior(_delta: float, player: Node2D) -> void:
	var dir := (player.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
