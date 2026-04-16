extends Node

@export var ambient_volume_db: float = -21.0

@export var player_hum_base_volume_db: float = -40.0
@export var player_hum_max_volume_db: float = -25.0
@export var player_hum_base_pitch: float = 0.86
@export var player_hum_pitch_range: float = 0.26

@export var threat_min_volume_db: float = -34.0
@export var threat_max_volume_db: float = -7.0
@export var threat_proximity_sensitivity: float = 10.0
@export var threat_attack_speed: float = 2.4
@export var threat_release_speed: float = 1.2

@export var scan_tick_cooldown: float = 0.18

var _threat_intensity: float = 0.0
var _scan_tick_timer: float = 0.0

@onready var player_hum: AudioStreamPlayer = $PlayerHum
@onready var ambient_loop: AudioStreamPlayer = $AmbientLoop
@onready var threat_loop: AudioStreamPlayer = $ThreatLoop
@onready var scan_tick: AudioStreamPlayer = $ScanTick
@onready var collision_sfx: AudioStreamPlayer = $CollisionSFX
@onready var death_sfx: AudioStreamPlayer = $DeathSFX


func _process(delta: float) -> void:
	if _scan_tick_timer > 0.0:
		_scan_tick_timer = maxf(_scan_tick_timer - delta, 0.0)


func _exit_tree() -> void:
	_stop_and_release(player_hum)
	_stop_and_release(ambient_loop)
	_stop_and_release(threat_loop)
	_stop_and_release(scan_tick)
	_stop_and_release(collision_sfx)
	_stop_and_release(death_sfx)


func start() -> void:
	if ambient_loop.stream != null:
		ambient_loop.volume_db = ambient_volume_db
		if not ambient_loop.playing:
			ambient_loop.play()

	if player_hum.stream != null and not player_hum.playing:
		player_hum.play()


func set_player_motion(motion_ratio: float) -> void:
	var ratio: float = clampf(motion_ratio, 0.0, 1.0)
	player_hum.volume_db = lerpf(player_hum_base_volume_db, player_hum_max_volume_db, ratio)
	player_hum.pitch_scale = lerpf(player_hum_base_pitch, player_hum_base_pitch + player_hum_pitch_range, ratio)
	if player_hum.stream != null and not player_hum.playing:
		player_hum.play()


func update_threat(distance: float, delta: float) -> void:
	var sensitivity: float = maxf(threat_proximity_sensitivity, 0.01)
	var target_intensity: float = clampf(1.0 - (distance / sensitivity), 0.0, 1.0)
	var move_speed: float = threat_attack_speed if target_intensity > _threat_intensity else threat_release_speed
	_threat_intensity = move_toward(_threat_intensity, target_intensity, move_speed * delta)

	threat_loop.volume_db = lerpf(threat_min_volume_db, threat_max_volume_db, _threat_intensity)

	if _threat_intensity > 0.02 and threat_loop.stream != null and not threat_loop.playing:
		threat_loop.play()
	elif _threat_intensity <= 0.01 and threat_loop.playing:
		threat_loop.stop()


func play_scan_tick() -> void:
	if scan_tick.stream == null:
		return
	if _scan_tick_timer > 0.0:
		return

	scan_tick.play()
	_scan_tick_timer = scan_tick_cooldown


func play_collision_sfx() -> void:
	if collision_sfx.stream != null:
		collision_sfx.play()


func play_death_sfx() -> void:
	if death_sfx.stream != null:
		death_sfx.play()


func _stop_and_release(player: AudioStreamPlayer) -> void:
	if player == null:
		return
	player.stop()
	player.stream = null
