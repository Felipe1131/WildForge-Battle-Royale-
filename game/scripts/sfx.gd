class_name Sfx
extends RefCounted

const RATE := 22050

static var _cache: Dictionary = {}
static var enabled := true


static func clear_cache() -> void:
	_cache.clear()


static func get_stream(kind: String) -> AudioStreamWAV:
	if _cache.has(kind):
		return _cache[kind]
	var stream := _build(kind)
	_cache[kind] = stream
	return stream


static func play_3d(parent: Node, kind: String, position: Vector3, volume_db: float = -4.0) -> void:
	if not enabled:
		return
	if parent == null or not parent.is_inside_tree():
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = get_stream(kind)
	player.volume_db = volume_db
	player.max_distance = 26.0
	player.unit_size = 6.0
	var host: Node = parent.get_tree().current_scene
	if host == null:
		host = parent
	host.add_child(player)
	player.global_position = position
	player.play()
	player.finished.connect(player.queue_free)


static func play_ui(parent: Node, kind: String, volume_db: float = -6.0) -> void:
	if not enabled:
		return
	if parent == null or not parent.is_inside_tree():
		return
	var player := AudioStreamPlayer.new()
	player.stream = get_stream(kind)
	player.volume_db = volume_db
	parent.add_child(player)
	player.play()
	player.finished.connect(player.queue_free)


static func _build(kind: String) -> AudioStreamWAV:
	var duration := 0.18
	match kind:
		"swing":
			duration = 0.17
		"hit":
			duration = 0.2
		"break":
			duration = 0.26
		"dash":
			duration = 0.3
		"craft":
			duration = 0.34
		"hurt":
			duration = 0.2
		"step":
			duration = 0.1

	var frames := int(RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var noise_state := 0.0

	for i in range(frames):
		var t := float(i) / float(RATE)
		var p := float(i) / float(frames)
		var sample := 0.0
		noise_state = _noise(i)

		match kind:
			"swing":
				var freq := lerpf(880.0, 240.0, p)
				sample = sin(TAU * freq * t) * 0.35 + noise_state * 0.5
				sample *= _env(p, 0.05, 0.9)
			"hit":
				sample = sin(TAU * lerpf(190.0, 70.0, p) * t) * 0.75
				sample += noise_state * 0.45 * (1.0 - p)
				sample *= _env(p, 0.01, 0.55)
			"break":
				sample = noise_state * 0.85 + sin(TAU * 90.0 * t) * 0.25
				sample *= _env(p, 0.01, 0.7)
			"dash":
				sample = noise_state * 0.8
				sample *= _env(p, 0.35, 0.9)
				sample += sin(TAU * lerpf(160.0, 420.0, p) * t) * 0.12
			"craft":
				var note := 660.0 if p < 0.5 else 880.0
				sample = sin(TAU * note * t) * 0.35 + sin(TAU * note * 2.0 * t) * 0.12
				sample *= _env(p, 0.08, 0.85)
			"hurt":
				sample = sin(TAU * lerpf(320.0, 140.0, p) * t) * 0.6 + noise_state * 0.25
				sample *= _env(p, 0.01, 0.6)
			"step":
				sample = noise_state * 0.5 * _env(p, 0.02, 0.4)
			_:
				sample = noise_state * 0.3 * _env(p, 0.02, 0.5)

		var value := int(clampf(sample, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, value)

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream


static func _env(p: float, attack: float, decay: float) -> float:
	var a := clampf(p / maxf(attack, 0.001), 0.0, 1.0)
	var d := clampf((1.0 - p) / maxf(decay, 0.001), 0.0, 1.0)
	return a * d


static func _noise(i: int) -> float:
	var x := sin(float(i) * 12.9898) * 43758.5453
	return (x - floor(x)) * 2.0 - 1.0
