extends Node

signal memory_updated(entries: Array, newest_entries: Array)

@export var snapshot_lifetime: float = 3.0
@export var max_entries: int = 160

var _elapsed_time: float = 0.0
var _entries: Dictionary = {}


func _process(delta: float) -> void:
	_elapsed_time += delta
	var changed: bool = _age_entries()
	if changed:
		memory_updated.emit(get_entries(), [])


func clear() -> void:
	_entries.clear()
	memory_updated.emit([], [])


func add_snapshot_hits(snapshot_hits: Array) -> void:
	var newest_entries: Array = []

	for hit in snapshot_hits:
		if not (hit is Dictionary):
			continue

		var hit_data: Dictionary = hit
		var memory_id: int = int(hit_data.get("memory_id", -1))
		if memory_id == -1:
			continue

		var entry: Dictionary = hit_data.duplicate(true)
		entry["capture_time"] = _elapsed_time
		entry["age"] = 0.0
		entry["freshness"] = 1.0
		_entries[memory_id] = entry
		newest_entries.append(entry.duplicate(true))

	_trim_to_max_entries()
	memory_updated.emit(get_entries(), newest_entries)


func get_entries() -> Array:
	var entries: Array = []
	for entry in _entries.values():
		entries.append(entry.duplicate(true))

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if float(a.get("freshness", 0.0)) == float(b.get("freshness", 0.0)):
			return float(a.get("distance", 9999.0)) < float(b.get("distance", 9999.0))
		return float(a.get("freshness", 0.0)) > float(b.get("freshness", 0.0))
	)

	return entries


func _age_entries() -> bool:
	var changed: bool = false
	var keys: Array = _entries.keys()
	for memory_id in keys:
		var entry: Dictionary = _entries[memory_id]
		var capture_time: float = float(entry.get("capture_time", _elapsed_time))
		var age: float = _elapsed_time - capture_time
		entry["age"] = age
		entry["freshness"] = clampf(1.0 - (age / maxf(snapshot_lifetime, 0.01)), 0.0, 1.0)

		if age > snapshot_lifetime:
			_entries.erase(memory_id)
			changed = true

	return changed


func _trim_to_max_entries() -> void:
	if _entries.size() <= max_entries:
		return

	var sorted_keys: Array = _entries.keys()
	sorted_keys.sort_custom(func(a: Variant, b: Variant) -> bool:
		var entry_a: Dictionary = _entries[a]
		var entry_b: Dictionary = _entries[b]
		return float(entry_a.get("capture_time", 0.0)) < float(entry_b.get("capture_time", 0.0))
	)

	var to_remove: int = _entries.size() - max_entries
	for i in range(to_remove):
		_entries.erase(sorted_keys[i])
