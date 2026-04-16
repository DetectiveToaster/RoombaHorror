extends ColorRect

@export var base_alpha: float = 0.01
@export var noise_intensity: float = 0.1
@export var flicker_speed: float = 7.0
@export var random_step_rate: float = 9.0

var _noise_target: float = 0.0
var _noise_state: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_alpha()


func set_noise_intensity(value: float) -> void:
	noise_intensity = maxf(value, 0.0)


func _process(delta: float) -> void:
	if randf() < delta * random_step_rate:
		_noise_target = randf_range(0.0, noise_intensity)

	_noise_state = lerpf(_noise_state, _noise_target, flicker_speed * delta)
	_apply_alpha()


func _apply_alpha() -> void:
	var alpha: float = clampf(base_alpha + _noise_state, 0.0, 0.35)
	color.a = alpha
