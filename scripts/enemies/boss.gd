## Boss enemy with alternating spread and burst attacks. Gets faster and
## fires more often when below half health.
class_name BossEnemy
extends EnemyBase

@export var enemy_bullet_scene: PackedScene
@export var preferred_distance: float = 380.0
@export var fire_rate: float = Constants.BOSS_FIRE_RATE

var _shoot_timer: float = 1.0
var _pattern: int = 0


func _init() -> void:
	max_hp = Constants.BOSS_HP
	speed = Constants.BOSS_SPEED
	damage = Constants.BOSS_DAMAGE
	score_value = Constants.BOSS_SCORE
	contact_radius = 64.0
	fire_rate = Constants.BOSS_FIRE_RATE


func _on_ready_setup() -> void:
	_shoot_timer = 1.0


## Boss scaling is tied to boss tier (wave / 10) rather than per-wave growth.
func configure(p_wave: int) -> void:
	wave = p_wave
	var tier := maxi(1, int(p_wave / Constants.BOSS_WAVE_INTERVAL))
	max_hp = int(round(float(max_hp) * (1.0 + 0.5 * (tier - 1))))
	speed *= 1.0 + 0.02 * p_wave
	current_hp = max_hp


func _behavior(delta: float, player: Node2D) -> void:
	var to_player := player.global_position - global_position
	var dist := to_player.length()

	if dist > preferred_distance:
		velocity = to_player.normalized() * speed
	elif dist < preferred_distance - 80.0:
		velocity = -to_player.normalized() * speed * 0.4
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	_shoot_timer = maxf(0.0, _shoot_timer - delta)
	if _shoot_timer <= 0.0:
		_attack(player)
		var enraged := current_hp < max_hp * 0.5
		_shoot_timer = fire_rate * (0.55 if enraged else 1.0)


func _attack(player: Node2D) -> void:
	_pattern = (_pattern + 1) % 2
	if _pattern == 0:
		_spread_shot(player)
	else:
		_burst(player)


func _spread_shot(player: Node2D) -> void:
	var base := (player.global_position - global_position).normalized()
	for i in range(-2, 3):
		var dir := base.rotated(deg_to_rad(i * 13.0))
		spawn_bullet(enemy_bullet_scene, dir, Constants.ENEMY_BULLET_DAMAGE)


func _burst(player: Node2D) -> void:
	var base := (player.global_position - global_position).normalized()
	for i in 3:
		var dir := base.rotated(deg_to_rad(randf_range(-7.0, 7.0)))
		spawn_bullet(enemy_bullet_scene, dir, Constants.ENEMY_BULLET_DAMAGE)
