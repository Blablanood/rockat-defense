## Small stateless helpers shared across scenes.
class_name Helpers
extends RefCounted


## Returns a random Y position inside the arena spawn band.
static func random_spawn_y() -> float:
	return randf_range(
		Constants.SPAWN_MARGIN_Y,
		Constants.SCREEN_HEIGHT - Constants.SPAWN_MARGIN_Y
	)


## Clamp a point so a body of `radius` stays fully on screen.
static func clamp_to_screen(pos: Vector2, radius: float) -> Vector2:
	return Vector2(
		clampf(pos.x, radius, Constants.SCREEN_WIDTH - radius),
		clampf(pos.y, radius, Constants.SCREEN_HEIGHT - radius)
	)


## Convert degrees to a direction vector.
static func deg_to_dir(deg: float) -> Vector2:
	return Vector2.RIGHT.rotated(deg_to_rad(deg))


## Return a human-friendly label for a stat-boost key.
static func stat_boost_label(key: String) -> String:
	match key:
		"damage":
			return "Rocket Damage +25%"
		"max_hp":
			return "Max HP +20"
		"rocket_speed":
			return "Rocket Speed +20%"
		_:
			return key.capitalize()


## Return a description for an ability key.
static func ability_description(key: String) -> String:
	match key:
		"shield":
			return "Gain a shield that blocks damage for 3 seconds."
		"heal":
			return "Restore %d HP instantly." % Constants.HEAL_AMOUNT
		"multishot":
			return "Your next shot fires %d rockets in a spread." % Constants.MULTISHOT_COUNT
		_:
			return ""
