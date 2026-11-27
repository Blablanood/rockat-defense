## Heads-up display: health, wave, score and ability buttons.
extends CanvasLayer

@onready var health_bar: ProgressBar = $HealthBar
@onready var health_label: Label = $HealthLabel
@onready var wave_label: Label = $WaveLabel
@onready var score_label: Label = $ScoreLabel
@onready var shield_button: Button = $AbilityBar/ShieldButton
@onready var heal_button: Button = $AbilityBar/HealButton
@onready var multishot_button: Button = $AbilityBar/MultishotButton
@onready var pause_button: Button = $PauseButton


func _ready() -> void:
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.wave_changed.connect(_on_wave_changed)
	GameManager.abilities_changed.connect(_on_abilities_changed)

	shield_button.pressed.connect(_use.bind("shield"))
	heal_button.pressed.connect(_use.bind("heal"))
	multishot_button.pressed.connect(_use.bind("multishot"))
	pause_button.pressed.connect(_on_pause_pressed)

	_on_health_changed(GameManager.current_hp, GameManager.max_hp)
	_on_score_changed(GameManager.score)
	_on_wave_changed(GameManager.current_wave)
	_on_abilities_changed(GameManager.abilities)


func _process(_delta: float) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		return
	if Input.is_action_just_pressed("use_ability_1"):
		_use("shield")
	if Input.is_action_just_pressed("use_ability_2"):
		_use("heal")
	if Input.is_action_just_pressed("use_ability_3"):
		_use("multishot")


func _use(key: String) -> void:
	GameManager.use_ability(key)


func _on_pause_pressed() -> void:
	GameManager.set_paused(true)


func _on_health_changed(current: int, max_hp: int) -> void:
	health_bar.max_value = float(max_hp)
	health_bar.value = float(current)
	health_label.text = "%d / %d" % [current, max_hp]

	var ratio := float(current) / float(max_hp) if max_hp > 0 else 0.0
	var fill := health_bar.get_theme_stylebox("fill")
	if fill is StyleBoxFlat:
		if ratio > 0.5:
			fill.bg_color = Color(0.4, 0.85, 0.5)
		elif ratio > 0.25:
			fill.bg_color = Color(0.98, 0.78, 0.3)
		else:
			fill.bg_color = Color(0.95, 0.4, 0.4)


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: %d" % new_score


func _on_wave_changed(wave_number: int) -> void:
	wave_label.text = "Wave %d" % wave_number


func _on_abilities_changed(abilities: Dictionary) -> void:
	_update_button(shield_button, "Shield", int(abilities.get("shield", 0)))
	_update_button(heal_button, "Heal", int(abilities.get("heal", 0)))
	_update_button(multishot_button, "Multi-shot", int(abilities.get("multishot", 0)))


func _update_button(button: Button, label: String, count: int) -> void:
	button.text = "%s  ×%d" % [label, count]
	button.disabled = count <= 0
