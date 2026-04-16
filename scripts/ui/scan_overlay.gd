extends Control

@export var fade_speed: float = 0.75
@export var display_hold_duration: float = 1.0

@onready var result_label: Label = $MarginContainer/Label
@onready var visual_noise: ColorRect = $VisualNoise

var _hold_timer: float = 0.0


func _ready() -> void:
	result_label.text = ""
	result_label.modulate.a = 0.0


func display_result(label_text: String, confidence: int) -> void:
	result_label.text = "%s (%d%%)" % [label_text, confidence]
	result_label.modulate.a = 1.0
	_hold_timer = display_hold_duration


func display_text(text: String) -> void:
	result_label.text = text
	result_label.modulate.a = 1.0
	_hold_timer = display_hold_duration


func set_display_hold_duration(duration: float) -> void:
	display_hold_duration = maxf(duration, 0.0)


func set_noise_intensity(value: float) -> void:
	if visual_noise != null and visual_noise.has_method("set_noise_intensity"):
		visual_noise.call("set_noise_intensity", value)


func _process(delta: float) -> void:
	if _hold_timer > 0.0:
		_hold_timer = maxf(_hold_timer - delta, 0.0)
		return

	result_label.modulate.a = maxf(result_label.modulate.a - fade_speed * delta, 0.0)
