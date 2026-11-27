## Projectile fired by shooter enemies and the boss.
extends Area2D

var direction: Vector2 = Vector2.LEFT
var speed: float = Constants.ENEMY_BULLET_SPEED
var damage: int = Constants.ENEMY_BULLET_DAMAGE

var _spent: bool = false


func _ready() -> void:
	add_to_group("enemy_projectiles")
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	position += direction * speed * delta

	if (
		position.x > Constants.SCREEN_WIDTH + 60.0
		or position.x < Constants.DESPAWN_X
		or position.y < -60.0
		or position.y > Constants.SCREEN_HEIGHT + 60.0
	):
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	if body.is_in_group("player"):
		_spent = true
		GameManager.take_damage(damage)
		queue_free()
