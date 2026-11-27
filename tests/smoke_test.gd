## Headless smoke test. Runs logic checks against the autoloads and scenes,
## prints PASS/FAIL lines, and quits with a non-zero code on any failure.
## Run with: godot --headless res://tests/smoke_test.tscn
extends Node

var _pass: int = 0
var _fail: int = 0


func _ready() -> void:
	_test_constants()
	_test_game_manager()
	_test_abilities()
	_test_waves()
	_test_balance()
	_test_entities()
	_test_rocket()

	print("---------------------------------------------")
	print("SMOKE TEST: %d passed, %d failed" % [_pass, _fail])
	print("---------------------------------------------")
	get_tree().quit(0 if _fail == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		_pass += 1
	else:
		_fail += 1
		printerr("FAIL: %s" % label)


func _test_constants() -> void:
	_check(Constants.PLAYER_MAX_HP == 100, "PLAYER_MAX_HP is 100")
	_check(Constants.BOSS_WAVE_INTERVAL == 10, "boss every 10 waves")
	_check(Constants.WAVE_INTERMISSION > 0.0, "waves have a rest gap")


func _test_game_manager() -> void:
	GameManager.reset_run()
	_check(GameManager.current_hp == 100, "reset sets full hp")

	GameManager.start_game()
	_check(GameManager.state == GameManager.State.PLAYING, "start_game -> PLAYING")

	GameManager.invulnerable_time = 0.0
	GameManager.take_damage(30)
	_check(GameManager.current_hp == 70, "take_damage 30 -> 70")

	GameManager.take_damage(30)
	_check(GameManager.current_hp == 70, "i-frames block second hit")

	GameManager.invulnerable_time = 0.0
	GameManager.take_damage(30)
	_check(GameManager.current_hp == 40, "hit lands after i-frames end")

	GameManager.heal(100)
	_check(GameManager.current_hp == 100, "heal clamps to max")

	GameManager.reset_run()
	GameManager.apply_stat_boost("damage")
	_check(GameManager.get_rocket_damage() == 13, "damage boost -> 13")

	GameManager.apply_stat_boost("max_hp")
	GameManager.apply_stat_boost("max_hp")
	_check(GameManager.max_hp == 140, "two hp boosts -> 140 max")

	GameManager.apply_stat_boost("rocket_speed")
	_check(is_equal_approx(GameManager.get_rocket_speed(), 840.0), "rocket speed boost -> 840")


func _test_abilities() -> void:
	GameManager.reset_run()

	_check(not GameManager.has_ability("shield"), "no shield initially")
	GameManager.unlock_ability("shield")
	_check(GameManager.has_ability("shield"), "shield unlocked")
	_check(GameManager.use_ability("shield"), "shield used")
	_check(is_equal_approx(GameManager.invulnerable_time, Constants.SHIELD_DURATION), "shield grants i-frames")
	_check(not GameManager.has_ability("shield"), "shield consumed")

	GameManager.unlock_ability("multishot")
	GameManager.use_ability("multishot")
	_check(GameManager.consume_multishot(), "multishot charge available")
	_check(not GameManager.consume_multishot(), "multishot charge spent")

	GameManager.current_hp = 10
	GameManager.unlock_ability("heal")
	GameManager.use_ability("heal")
	_check(GameManager.current_hp == 10 + Constants.HEAL_AMOUNT, "heal ability restores hp")


func _test_waves() -> void:
	var w1 := WaveManager._build_composition(1)
	_check(w1.size() >= 3, "wave 1 has at least 3 enemies")
	_check(not w1.has("boss"), "wave 1 has no boss")

	var w10 := WaveManager._build_composition(10)
	_check(w10.has("boss"), "wave 10 includes a boss")

	var w20 := WaveManager._build_composition(20)
	_check(w20.has("boss"), "wave 20 includes a boss")

	_check(WaveManager.get_hp_multiplier(10) > 1.0, "hp scales up with waves")
	_check(WaveManager.get_speed_multiplier(10) > 1.0, "speed scales up with waves")


func _test_balance() -> void:
	var types1 := EnemyTypes.available_types(1)
	_check(types1.size() == 1 and types1[0] == "walker", "only walkers available on wave 1")
	_check(not EnemyTypes.available_types(10).has("shooter"), "no shooters before the first boss")
	_check(EnemyTypes.available_types(11).has("shooter"), "shooters unlock after the wave 10 boss")
	_check(not EnemyTypes.available_types(20).has("tank"), "no tanks before the second boss")
	_check(EnemyTypes.available_types(21).has("tank"), "tanks unlock after the wave 20 boss")
	_check(EnemyTypes.count_for("shooter", 10) == 0, "no shooters at wave 10")
	_check(EnemyTypes.count_for("shooter", 11) == 1, "exactly 1 shooter on wave 11")
	_check(EnemyTypes.count_for("tank", 21) == 1, "exactly 1 tank on wave 21")

	var w11 := WaveManager._build_composition(11)
	_check(w11.count("shooter") == 1, "wave 11 composition has 1 shooter")
	_check(w11.count("tank") == 0, "wave 11 composition has no tank")
	_check(
		WaveManager._build_composition(30).size() <= Constants.WAVE_MAX_ENEMIES,
		"wave size stays under the cap"
	)

	_check(EnemyTypes.scene_path("walker").ends_with("walker.tscn"), "registry resolves walker scene")
	_check(Constants.SHOOTER_FIRE_RATE >= 2.0, "shooter fire rate is slower")

	var walker = load("res://scenes/enemies/walker.tscn").instantiate()
	var shooter = load("res://scenes/enemies/shooter.tscn").instantiate()
	var tank = load("res://scenes/enemies/tank.tscn").instantiate()
	walker.configure(1)
	shooter.configure(1)
	tank.configure(1)

	_check(walker.max_hp <= Constants.PLAYER_START_DAMAGE, "walker is one-shot at wave 1")
	_check(shooter.max_hp < walker.max_hp, "shooter has less hp than walker")
	_check(Constants.ENEMY_BULLET_DAMAGE > Constants.WALKER_DAMAGE, "shooter hits harder than walker")
	_check(tank.max_hp > walker.max_hp, "tank is still the beefiest")
	_check(Constants.TANK_HP < 90, "tank hp reduced from the old value")

	walker.free()
	shooter.free()
	tank.free()


func _test_entities() -> void:
	var cases := {
		"walker": "res://scenes/enemies/walker.tscn",
		"shooter": "res://scenes/enemies/shooter.tscn",
		"tank": "res://scenes/enemies/tank.tscn",
		"boss": "res://scenes/enemies/boss.tscn",
	}
	for name in cases:
		var packed: PackedScene = load(cases[name])
		_check(packed != null, "%s scene loads" % name)
		if packed == null:
			continue
		var enemy = packed.instantiate()
		enemy.configure(1)
		add_child(enemy)
		_check(enemy.current_hp > 0, "%s has hp after configure" % name)
		_check(enemy.collision_mask == 3, "%s collides with enemies + player" % name)
		_check(_health_bar_count(enemy) >= 2, "%s has an overhead health bar" % name)
		enemy.take_damage(99999)
		_check(enemy.is_queued_for_deletion(), "%s dies from lethal damage" % name)
		await get_tree().process_frame


func _health_bar_count(enemy: Node) -> int:
	var count := 0
	for child in enemy.get_children():
		if child is ColorRect:
			count += 1
	return count


func _test_rocket() -> void:
	var packed: PackedScene = load("res://scenes/weapons/rocket.tscn")
	var rocket = packed.instantiate()
	rocket.direction = Vector2.RIGHT
	rocket.speed = 700.0
	var start_x: float = rocket.position.x
	rocket._physics_process(0.1)
	_check(is_equal_approx(rocket.position.x - start_x, 70.0), "rocket travels right")
	rocket.free()
