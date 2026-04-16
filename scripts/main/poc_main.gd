extends Node3D

const ACTION_KEY_MAP := {
	"move_forward": KEY_W,
	"move_back": KEY_S,
	"turn_left": KEY_A,
	"turn_right": KEY_D,
	"restart": KEY_R,
	"debug_toggle": KEY_F1,
}

@export var player_scale: float = 0.78
@export var max_snapshot_visibility_distance: float = 9.5
@export var min_snapshot_visibility_distance: float = 2.2
@export var base_fog_density: float = 0.08
@export var snapshot_visibility_decay_speed: float = 0.55

@export var scan_interval: float = 2.7
@export var snapshot_lifetime: float = 3.2
@export var render_density: int = 80
@export var decay_speed: float = 8.0
@export var instability_intensity: float = 0.08
@export var manual_debug_scan_enabled: bool = true

@export var visual_noise_intensity: float = 0.14
@export var classification_display_duration: float = 1.0

@export var ambient_volume_db: float = -21.0
@export var player_hum_base_volume_db: float = -25.0
@export var player_hum_max_volume_db: float = -13.0
@export var threat_min_volume_db: float = -34.0
@export var threat_max_volume_db: float = -7.0
@export var threat_proximity_sensitivity: float = 10.0

var _is_restarting: bool = false
var _snapshot_visibility_strength: float = 0.0
var _visual_noise_state: float = 0.0
var _latest_classification: Dictionary = {
	"label": "Unknown",
	"confidence": 0,
}

@onready var player: CharacterBody3D = $Player
@onready var scan_origin: Node3D = $Player/ScanOrigin
@onready var presence: CharacterBody3D = $Presence

@onready var scan_system: Node = $Systems/ScanSystem
@onready var snapshot_memory: Node = $Systems/SnapshotMemory
@onready var snapshot_renderer: Node3D = $Systems/SnapshotRenderer
@onready var classifier: Node = $Systems/Classifier
@onready var noise_model: Node = $Systems/NoiseModel

@onready var overlay: Node = $UI/ScanOverlay
@onready var audio_handler: Node = $AudioHandler
@onready var world_environment_node: WorldEnvironment = $WorldEnvironment


func _ready() -> void:
	randomize()
	_ensure_input_actions()
	_apply_player_scale()
	_apply_audio_tuning()
	_apply_snapshot_tuning()

	if classifier.has_method("set_noise_model"):
		classifier.call("set_noise_model", noise_model)

	if scan_system.has_signal("snapshot_captured"):
		scan_system.snapshot_captured.connect(_on_snapshot_captured)
	if scan_system.has_method("start_scanning"):
		scan_system.call("start_scanning", scan_origin, self, [player])

	if snapshot_memory.has_signal("memory_updated"):
		snapshot_memory.memory_updated.connect(_on_snapshot_memory_updated)

	if player.has_signal("restart_requested"):
		player.restart_requested.connect(_reload_scene)
	if player.has_signal("presence_contact"):
		player.presence_contact.connect(_on_player_contact)
	if player.has_signal("collision_bump"):
		player.collision_bump.connect(_on_player_collision_bump)
	if presence.has_signal("player_contact"):
		presence.player_contact.connect(_on_player_contact)

	if audio_handler.has_method("start"):
		audio_handler.call("start")

	if overlay.has_method("set_noise_intensity"):
		overlay.call("set_noise_intensity", visual_noise_intensity)
	if overlay.has_method("set_display_hold_duration"):
		overlay.call("set_display_hold_duration", classification_display_duration)

	if overlay.has_method("display_text"):
		overlay.call("display_text", "SNAPSHOT MODE ONLINE")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("scan") and manual_debug_scan_enabled:
		if scan_system.has_method("request_manual_snapshot"):
			scan_system.call("request_manual_snapshot")


func _ensure_input_actions() -> void:
	for action_name in ACTION_KEY_MAP.keys():
		var keycode: Key = ACTION_KEY_MAP[action_name]
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)

		var has_key_binding: bool = false
		for action_event in InputMap.action_get_events(action_name):
			if action_event is InputEventKey and action_event.physical_keycode == keycode:
				has_key_binding = true
				break

		if has_key_binding:
			continue

		var key_event := InputEventKey.new()
		key_event.physical_keycode = keycode
		key_event.keycode = keycode
		InputMap.action_add_event(action_name, key_event)


func _apply_snapshot_tuning() -> void:
	scan_system.set("scan_interval", scan_interval)
	scan_system.set("manual_debug_scan_enabled", manual_debug_scan_enabled)

	snapshot_memory.set("snapshot_lifetime", snapshot_lifetime)

	snapshot_renderer.set("render_density", render_density)
	snapshot_renderer.set("decay_speed", decay_speed)
	snapshot_renderer.set("instability_intensity", instability_intensity)


func _apply_player_scale() -> void:
	player.scale = Vector3.ONE * maxf(player_scale, 0.1)
	if player.has_method("set_visibility_distance"):
		player.call("set_visibility_distance", max_snapshot_visibility_distance)


func _apply_audio_tuning() -> void:
	audio_handler.set("ambient_volume_db", ambient_volume_db)
	audio_handler.set("player_hum_base_volume_db", player_hum_base_volume_db)
	audio_handler.set("player_hum_max_volume_db", player_hum_max_volume_db)
	audio_handler.set("threat_min_volume_db", threat_min_volume_db)
	audio_handler.set("threat_max_volume_db", threat_max_volume_db)
	audio_handler.set("threat_proximity_sensitivity", threat_proximity_sensitivity)


func _process(delta: float) -> void:
	_snapshot_visibility_strength = move_toward(_snapshot_visibility_strength, 0.0, snapshot_visibility_decay_speed * delta)
	_update_environment_visibility(delta)
	_update_audio_layers(delta)


func _update_environment_visibility(delta: float) -> void:
	if world_environment_node == null or world_environment_node.environment == null:
		return

	var visibility: float = lerpf(min_snapshot_visibility_distance, max_snapshot_visibility_distance, _snapshot_visibility_strength)
	var stale_factor: float = 1.0 - _snapshot_visibility_strength

	if randf() < delta * 7.0:
		_visual_noise_state = randf_range(-visual_noise_intensity, visual_noise_intensity) * stale_factor
	else:
		_visual_noise_state = lerpf(_visual_noise_state, 0.0, 1.8 * delta)

	var env: Environment = world_environment_node.environment
	env.set("fog_enabled", true)
	env.set("fog_depth_begin", maxf(0.2, visibility * 0.08))
	env.set("fog_depth_end", visibility)
	env.set("fog_depth_curve", 1.5)
	env.set("fog_density", base_fog_density + stale_factor * 0.08 + absf(_visual_noise_state) * 0.04)
	env.set("fog_aerial_perspective", 0.86)
	env.set("fog_light_energy", 0.6)
	env.set("adjustment_enabled", true)
	env.set("adjustment_brightness", 0.82 + _snapshot_visibility_strength * 0.12 + _visual_noise_state * 0.08)
	env.set("adjustment_contrast", 1.2 + stale_factor * 0.25)
	env.set("adjustment_saturation", 0.58)

	if overlay.has_method("set_noise_intensity"):
		overlay.call("set_noise_intensity", visual_noise_intensity + stale_factor * 0.18)


func _update_audio_layers(delta: float) -> void:
	var distance: float = player.global_position.distance_to(presence.global_position)
	var motion_ratio: float = 0.0
	if player.has_method("get_motion_ratio"):
		motion_ratio = float(player.call("get_motion_ratio"))

	if audio_handler.has_method("set_player_motion"):
		audio_handler.call("set_player_motion", motion_ratio)
	if audio_handler.has_method("update_threat"):
		audio_handler.call("update_threat", distance, delta)


func _on_snapshot_captured(snapshot_hits: Array) -> void:
	_snapshot_visibility_strength = 1.0

	if audio_handler.has_method("play_scan_tick"):
		audio_handler.call("play_scan_tick")

	if snapshot_memory.has_method("add_snapshot_hits"):
		snapshot_memory.call("add_snapshot_hits", snapshot_hits)

	_update_classification(snapshot_hits)


func _on_snapshot_memory_updated(entries: Array, _newest_entries: Array) -> void:
	if snapshot_renderer.has_method("set_snapshot_entries"):
		snapshot_renderer.call("set_snapshot_entries", entries)


func _update_classification(snapshot_hits: Array) -> void:
	if snapshot_hits.is_empty():
		_latest_classification = {
			"label": "Unknown",
			"confidence": 12,
		}
		if overlay.has_method("display_result"):
			overlay.call("display_result", "Unknown", 12)
		return

	var candidate: Dictionary = _pick_best_hit(snapshot_hits)
	var presence_distance: float = scan_origin.global_position.distance_to(presence.global_position)
	var result: Dictionary = classifier.classify(candidate, {
		"presence_distance": presence_distance,
	})
	_latest_classification = result

	if overlay.has_method("display_result"):
		overlay.call("display_result", String(result.get("label", "Unknown")), int(result.get("confidence", 0)))


func _pick_best_hit(snapshot_hits: Array) -> Dictionary:
	var best: Dictionary = snapshot_hits[0]
	for hit_variant in snapshot_hits:
		if not (hit_variant is Dictionary):
			continue
		var hit: Dictionary = hit_variant
		if _is_better_hit(hit, best):
			best = hit
	return best


func _is_better_hit(hit: Dictionary, current_best: Dictionary) -> bool:
	var hit_occlusion: float = float(hit.get("occlusion", 1.0))
	var best_occlusion: float = float(current_best.get("occlusion", 1.0))
	if hit_occlusion == best_occlusion:
		return float(hit.get("distance", 9999.0)) < float(current_best.get("distance", 9999.0))
	return hit_occlusion < best_occlusion


func _on_player_collision_bump() -> void:
	if audio_handler.has_method("play_collision_sfx"):
		audio_handler.call("play_collision_sfx")


func _on_player_contact() -> void:
	if _is_restarting:
		return

	_is_restarting = true
	if audio_handler.has_method("play_death_sfx"):
		audio_handler.call("play_death_sfx")
	if overlay.has_method("display_text"):
		overlay.call("display_text", "CONTACT")
	await get_tree().create_timer(0.3).timeout
	get_tree().reload_current_scene()


func _reload_scene() -> void:
	if _is_restarting:
		return
	_is_restarting = true
	get_tree().reload_current_scene()
