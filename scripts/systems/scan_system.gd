extends Node

signal snapshot_captured(snapshot_hits: Array)

@export var scan_interval: float = 2.5
@export var scan_radius: float = 10.0
@export var ray_count: int = 36
@export var max_snapshot_hits: int = 24
@export var manual_debug_scan_enabled: bool = true

var _is_active: bool = false
var _elapsed_time: float = 0.0
var _scan_timer: float = 0.0

var _origin_node: Node3D = null
var _world_node: Node3D = null
var _exclude_nodes: Array = []


func start_scanning(origin_node: Node3D, world_node: Node3D, exclude_nodes: Array = []) -> void:
	_origin_node = origin_node
	_world_node = world_node
	_exclude_nodes = exclude_nodes.duplicate()
	_is_active = true
	_elapsed_time = 0.0
	_scan_timer = 0.0


func stop_scanning() -> void:
	_is_active = false


func request_manual_snapshot() -> void:
	if not manual_debug_scan_enabled:
		return
	_capture_snapshot()


func _process(delta: float) -> void:
	if not _is_active or _origin_node == null or _world_node == null:
		return

	_elapsed_time += delta
	_scan_timer += delta

	if _scan_timer < maxf(scan_interval, 0.01):
		return

	_scan_timer = 0.0
	_capture_snapshot()


func _capture_snapshot() -> void:
	if _origin_node == null or _world_node == null:
		return

	var hits: Array = _perform_single_scan(_origin_node.global_position, _world_node.get_world_3d().direct_space_state)
	snapshot_captured.emit(hits)


func _perform_single_scan(origin: Vector3, space_state: PhysicsDirectSpaceState3D) -> Array:
	var buckets: Dictionary = {}
	var exclude_rids: Array = _build_exclude_rids()

	for i in range(ray_count):
		var angle: float = (TAU / float(ray_count)) * float(i)
		var direction: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + direction * scan_radius)
		query.exclude = exclude_rids
		query.collide_with_areas = false
		query.hit_from_inside = false

		var hit: Dictionary = space_state.intersect_ray(query)
		if hit.is_empty():
			continue

		var collider: Variant = hit.get("collider")
		var memory_id: int = _resolve_memory_id(collider, hit.position, i)
		if not buckets.has(memory_id):
			buckets[memory_id] = {
				"entry": _make_entry(origin, hit, collider, memory_id),
				"hit_count": 1,
			}
		else:
			var bucket: Dictionary = buckets[memory_id]
			bucket["hit_count"] = int(bucket.get("hit_count", 0)) + 1
			var entry: Dictionary = bucket["entry"]
			var distance: float = origin.distance_to(hit.position)
			if distance < float(entry.get("distance", 9999.0)):
				entry["distance"] = distance
				entry["world_position"] = hit.position
				entry["hit_normal"] = hit.normal
			bucket["entry"] = entry
			buckets[memory_id] = bucket

	var results: Array = []
	for bucket_variant in buckets.values():
		var bucket: Dictionary = bucket_variant
		var entry: Dictionary = bucket["entry"]
		var coverage: float = float(bucket.get("hit_count", 0)) / float(ray_count)
		entry["occlusion"] = clampf(1.0 - coverage * 4.0, 0.0, 1.0)
		results.append(entry)

	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("distance", 9999.0)) < float(b.get("distance", 9999.0))
	)

	if results.size() > max_snapshot_hits:
		results.resize(max_snapshot_hits)

	return results


func _make_entry(origin: Vector3, hit: Dictionary, collider: Variant, memory_id: int) -> Dictionary:
	var dimensions: Vector2 = _estimate_dimensions(collider)
	return {
		"memory_id": memory_id,
		"source_id": memory_id,
		"source_name": _collider_name(collider),
		"world_position": hit.position,
		"distance": origin.distance_to(hit.position),
		"hit_normal": hit.normal,
		"estimated_width": dimensions.x,
		"estimated_height": dimensions.y,
		"is_moving": _is_collider_moving(collider),
		"is_presence": collider is Node and collider.is_in_group("presence"),
		"occlusion": 0.0,
	}


func _resolve_memory_id(collider: Variant, position: Vector3, fallback_index: int) -> int:
	if collider is Object:
		return collider.get_instance_id()

	# Quantized fallback key for non-object hits.
	var qx: int = int(round(position.x * 10.0))
	var qy: int = int(round(position.y * 10.0))
	var qz: int = int(round(position.z * 10.0))
	return int((qx * 73856093) ^ (qy * 19349663) ^ (qz * 83492791) ^ fallback_index)


func _build_exclude_rids() -> Array:
	var rids: Array = []
	for item in _exclude_nodes:
		if item is CollisionObject3D:
			rids.append(item.get_rid())
		elif item is RID:
			rids.append(item)
	return rids


func _collider_name(collider: Variant) -> String:
	if collider is Node:
		return collider.name
	return "Unknown"


func _is_collider_moving(collider: Variant) -> bool:
	if collider is CharacterBody3D:
		return collider.velocity.length() > 0.2
	if collider is RigidBody3D:
		return collider.linear_velocity.length() > 0.2
	return false


func _estimate_dimensions(collider: Variant) -> Vector2:
	var width: float = 0.8
	var height: float = 0.8

	if not (collider is CollisionObject3D):
		return Vector2(width, height)

	var owners: PackedInt32Array = collider.get_shape_owners()
	for owner_id in owners:
		var shape_count: int = collider.shape_owner_get_shape_count(owner_id)
		for shape_idx in range(shape_count):
			var shape: Shape3D = collider.shape_owner_get_shape(owner_id, shape_idx)
			if shape is BoxShape3D:
				var size: Vector3 = shape.size
				width = maxf(width, maxf(size.x, size.z))
				height = maxf(height, size.y)
			elif shape is CapsuleShape3D:
				width = maxf(width, shape.radius * 2.0)
				height = maxf(height, shape.height + shape.radius * 2.0)
			elif shape is CylinderShape3D:
				width = maxf(width, shape.radius * 2.0)
				height = maxf(height, shape.height)
			elif shape is SphereShape3D:
				width = maxf(width, shape.radius * 2.0)
				height = maxf(height, shape.radius * 2.0)

	return Vector2(width, height)
