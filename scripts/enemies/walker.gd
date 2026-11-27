## Basic melee enemy. Walks straight at the player.
class_name WalkerEnemy
extends EnemyBase


func _init() -> void:
	max_hp = Constants.WALKER_HP
	speed = Constants.WALKER_SPEED
	damage = Constants.WALKER_DAMAGE
	score_value = Constants.WALKER_SCORE


func _behavior(_delta: float, player: Node2D) -> void:
	var dir := (player.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
