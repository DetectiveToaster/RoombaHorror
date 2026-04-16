extends Node

@export var distance_falloff: float = 4.8
@export var occlusion_penalty: float = 35.0
@export var staleness_penalty: float = 28.0
@export var moving_humanoid_bonus: float = 14.0
@export var tall_humanoid_bonus: float = 18.0
@export var narrow_humanoid_bonus: float = 8.0

var noise_model: Node = null


func _ready() -> void:
	if noise_model == null:
		noise_model = get_node_or_null("../NoiseModel")


func set_noise_model(model: Node) -> void:
	noise_model = model


func classify(hit: Dictionary, context: Dictionary = {}) -> Dictionary:
	var distance: float = float(hit.get("distance", 0.0))
	var width: float = float(hit.get("estimated_width", 1.0))
	var height: float = float(hit.get("estimated_height", 1.0))
	var is_moving: bool = bool(hit.get("is_moving", false))
	var occlusion: float = float(hit.get("occlusion", 0.0))
	var freshness: float = float(hit.get("freshness", 1.0))

	var noise: float = randf_range(-8.0, 8.0)
	if noise_model != null and noise_model.has_method("get_noise"):
		noise = float(noise_model.call("get_noise", hit, context))

	var confidence: float = 78.0
	confidence -= distance * distance_falloff
	confidence -= occlusion * occlusion_penalty
	confidence -= (1.0 - clampf(freshness, 0.0, 1.0)) * staleness_penalty
	confidence += noise
	confidence = clampf(confidence, 5.0, 95.0)

	var object_score: float = 24.0
	if height < 1.2:
		object_score += 12.0
	if width > 1.1:
		object_score += 10.0
	if not is_moving:
		object_score += 6.0

	var humanoid_score: float = 10.0
	if height > 1.35:
		humanoid_score += tall_humanoid_bonus
	if width < 1.0:
		humanoid_score += narrow_humanoid_bonus
	if is_moving:
		humanoid_score += moving_humanoid_bonus
	if bool(hit.get("is_presence", false)):
		humanoid_score += 16.0

	var unknown_score: float = 14.0 + occlusion * 40.0 + absf(noise) * 0.7
	if confidence < 28.0:
		unknown_score += 12.0
	if distance > 7.0:
		unknown_score += 10.0

	var label: String = "Unknown"
	var best_score: float = unknown_score
	if object_score > best_score:
		best_score = object_score
		label = "Object"
	if humanoid_score > best_score:
		best_score = humanoid_score
		label = "Humanoid"

	# Push low-certainty decisions back to Unknown to keep tension.
	if confidence < 20.0 or (label != "Unknown" and absf(object_score - humanoid_score) < 6.0):
		label = "Unknown"

	return {
		"label": label,
		"confidence": int(round(confidence)),
	}


func format_result(result: Dictionary) -> String:
	return "%s (%d%%)" % [String(result.get("label", "Unknown")), int(result.get("confidence", 0))]
