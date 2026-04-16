extends Node3D

@export var render_density: int = 80
@export var decay_speed: float = 7.5
@export var instability_intensity: float = 0.07
@export var patchy_disappearance: float = 0.32
@export var point_min_scale: float = 0.02
@export var point_max_scale: float = 0.11
@export var vertical_offset: float = 0.03

var _time: float = 0.0
var _marker_data: Dictionary = {}
var _update_tick: int = 0

var _fragment_mesh: BoxMesh


func _ready() -> void:
	_fragment_mesh = BoxMesh.new()
	_fragment_mesh.size = Vector3.ONE


func _exit_tree() -> void:
	for marker_entry_variant in _marker_data.values():
		if not (marker_entry_variant is Dictionary):
			continue
		var marker_entry: Dictionary = marker_entry_variant
		var marker_node_variant: Variant = marker_entry.get("node")
		if marker_node_variant is MeshInstance3D:
			var marker_node: MeshInstance3D = marker_node_variant
			marker_node.queue_free()
	_marker_data.clear()
	_fragment_mesh = null


func set_snapshot_entries(entries: Array) -> void:
	_update_tick += 1
	var tick: int = _update_tick

	var kept: int = 0
	for entry in entries:
		if kept >= render_density:
			break
		if not (entry is Dictionary):
			continue

		var snapshot: Dictionary = entry
		var memory_id: int = int(snapshot.get("memory_id", -1))
		if memory_id == -1:
			continue

		var marker_entry: Dictionary = _marker_data.get(memory_id, {})
		if marker_entry.is_empty():
			marker_entry = _create_marker(memory_id)

		marker_entry["seen_tick"] = tick
		marker_entry["target_freshness"] = clampf(float(snapshot.get("freshness", 0.0)), 0.0, 1.0)
		marker_entry["base_position"] = Vector3(snapshot.get("world_position", Vector3.ZERO)) + Vector3.UP * vertical_offset
		marker_entry["age"] = float(snapshot.get("age", 0.0))
		_marker_data[memory_id] = marker_entry
		kept += 1

	for memory_id in _marker_data.keys():
		var existing: Dictionary = _marker_data[memory_id]
		if int(existing.get("seen_tick", -1)) != tick:
			existing["target_freshness"] = 0.0
			_marker_data[memory_id] = existing


func _process(delta: float) -> void:
	_time += delta
	var dead_ids: Array = []

	for memory_id in _marker_data.keys():
		var marker_entry: Dictionary = _marker_data[memory_id]
		var display_freshness: float = float(marker_entry.get("display_freshness", 0.0))
		var target_freshness: float = float(marker_entry.get("target_freshness", 0.0))
		display_freshness = move_toward(display_freshness, target_freshness, decay_speed * delta)
		marker_entry["display_freshness"] = display_freshness
		_marker_data[memory_id] = marker_entry

		var marker_node: MeshInstance3D = marker_entry["node"]
		var material: StandardMaterial3D = marker_entry["material"]
		_update_marker(marker_node, material, marker_entry)

		if display_freshness <= 0.01 and target_freshness <= 0.01:
			dead_ids.append(memory_id)

	for memory_id in dead_ids:
		if not _marker_data.has(memory_id):
			continue
		var marker_node: MeshInstance3D = _marker_data[memory_id]["node"]
		marker_node.queue_free()
		_marker_data.erase(memory_id)


func _create_marker(memory_id: int) -> Dictionary:
	var marker_node := MeshInstance3D.new()
	marker_node.name = "SnapshotFragment_%d" % memory_id
	marker_node.mesh = _fragment_mesh
	marker_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.albedo_color = Color(0.23, 0.78, 1.0, 0.0)
	material.emission_enabled = true
	material.emission = Color(0.23, 0.78, 1.0, 1.0)
	material.emission_energy_multiplier = 0.0
	marker_node.material_override = material

	add_child(marker_node)

	return {
		"node": marker_node,
		"material": material,
		"display_freshness": 0.0,
		"target_freshness": 0.0,
		"base_position": Vector3.ZERO,
		"age": 0.0,
		"seed": randf() * TAU,
		"seen_tick": _update_tick,
	}


func _update_marker(marker_node: MeshInstance3D, material: StandardMaterial3D, marker_entry: Dictionary) -> void:
	var freshness: float = clampf(float(marker_entry.get("display_freshness", 0.0)), 0.0, 1.0)
	var age_ratio: float = 1.0 - freshness
	var seed: float = float(marker_entry.get("seed", 0.0))
	var base_position: Vector3 = marker_entry.get("base_position", Vector3.ZERO)

	var flicker: float = 0.7 + 0.3 * sin(_time * 15.0 + seed)
	var patch_threshold: float = patchy_disappearance * age_ratio
	var patch_gate: float = 1.0
	if randf() < patch_threshold * 0.12:
		patch_gate = 0.0

	var instability: float = age_ratio * instability_intensity
	var jitter: Vector3 = Vector3(
		sin(_time * 8.0 + seed),
		sin(_time * 5.0 + seed * 0.7),
		cos(_time * 7.0 + seed)
	) * instability
	marker_node.global_position = base_position + jitter

	var visibility: float = freshness * flicker * patch_gate
	var alpha: float = clampf(visibility, 0.0, 1.0)
	var scale_value: float = lerpf(point_min_scale, point_max_scale, freshness)
	marker_node.scale = Vector3.ONE * maxf(scale_value, 0.001)

	material.albedo_color = Color(0.23, 0.78, 1.0, alpha)
	material.emission_energy_multiplier = lerpf(0.05, 1.4, alpha)
