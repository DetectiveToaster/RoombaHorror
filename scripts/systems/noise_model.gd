extends Node

@export var base_randomness: float = 10.0
@export var distance_instability: float = 1.1
@export var movement_ambiguity: float = 6.0
@export var presence_instability_radius: float = 6.0
@export var presence_instability_strength: float = 5.0


func get_noise(hit: Dictionary, context: Dictionary = {}) -> float:
	var distance: float = float(hit.get("distance", 0.0))
	var is_moving: bool = bool(hit.get("is_moving", false))
	var presence_distance: float = float(context.get("presence_distance", INF))

	var value: float = randf_range(-base_randomness, base_randomness)
	value += randf_range(-distance * distance_instability, distance * distance_instability)

	if is_moving:
		value += randf_range(-movement_ambiguity, movement_ambiguity)

	if presence_distance < presence_instability_radius:
		var t: float = 1.0 - (presence_distance / presence_instability_radius)
		value += randf_range(-presence_instability_strength, presence_instability_strength) * t

	return value
