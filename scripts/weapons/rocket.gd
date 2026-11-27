## Player rocket projectile. Travels straight, damages the first enemy hit,
## then frees itself. Despawns when it leaves the screen.
extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = Constants.ROCKET_SPEED
var damage: int = Constants.ROCKET_DAMAGE

var _spent: bool = false


func _ready() -> void:
	add_to_group("player_projectiles")
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	position += direction * speed * delta

	if (
		position.x > Constants.SCREEN_WIDTH + 80.0
		or position.x < Constants.DESPAWN_X
		or position.y < -80.0
		or position.y > Constants.SCREEN_HEIGHT + 80.0
	):
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	if body.is_in_group("enemies"):
		_spent = true
		body.take_damage(damage)
		queue_free()
