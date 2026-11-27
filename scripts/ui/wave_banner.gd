## Big centred "Wave N" announcement shown during the rest gap.
extends CanvasLayer

@onready var label: Label = $Label

var _tween: Tween


func _ready() -> void:
	hide()


func show_wave(wave_number: int, duration: float) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()

	label.text = "Wave %d" % wave_number
	label.modulate = Color(1, 1, 1, 0)
	label.scale = Vector2(0.72, 0.72)
	show()

	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(label, "modulate:a", 1.0, 0.22)
	_tween.tween_property(label, "scale", Vector2.ONE, 0.32) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_tween.set_parallel(false)
	_tween.tween_interval(maxf(0.0, duration - 0.65))
	_tween.tween_property(label, "modulate:a", 0.0, 0.4)
	_tween.tween_callback(hide)
