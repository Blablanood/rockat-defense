## Modal menu shown between waves to pick a stat boost or an ability.
## Emits `choice_made` with the chosen key; the Game scene applies it.
extends CanvasLayer

signal choice_made(key: String)

@onready var title: Label = $Panel/Title
@onready var options: VBoxContainer = $Panel/Options


func _ready() -> void:
	hide()


func show_stat_choices() -> void:
	var entries := [
		{"key": "damage", "text": "Rocket Damage   —   +25% damage"},
		{"key": "max_hp", "text": "Max HP   —   +20 maximum health"},
		{"key": "rocket_speed", "text": "Rocket Speed   —   +20% travel speed"},
	]
	_build("Choose a Stat Boost", entries)


func show_ability_choices() -> void:
	var entries := [
		{"key": "shield", "text": "Shield   —   block damage for 3 seconds"},
		{"key": "heal", "text": "Heal   —   restore %d HP" % Constants.HEAL_AMOUNT},
		{"key": "multishot", "text": "Multi-shot   —   next shot fires 3 rockets"},
	]
	_build("Choose an Ability", entries)


func _build(title_text: String, entries: Array) -> void:
	title.text = title_text

	for child in options.get_children():
		options.remove_child(child)
		child.queue_free()

	for entry in entries:
		var button := Button.new()
		button.text = entry["text"]
		button.custom_minimum_size = Vector2(520, 56)
		button.add_theme_font_size_override("font_size", 20)
		button.pressed.connect(_on_choice.bind(entry["key"]))
		options.add_child(button)

	show()


func _on_choice(key: String) -> void:
	hide()
	choice_made.emit(key)
