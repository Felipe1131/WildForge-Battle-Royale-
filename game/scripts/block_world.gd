class_name BlockWorld
extends Node3D

signal block_broken(cell: Vector3i, block_type: String, drop_id: String, amount: int)
signal block_progress(cell: Vector3i, progress: float)

const INVALID_CELL := Vector3i(999999, 999999, 999999)
const HIDDEN_SCALE := 0.001
const CRACK_SHADER := preload("res://shaders/block_crack.gdshader")

@export var world_size := 40
@export var world_seed := 20261204

var _cells: Dictionary = {}
var _shapes: Dictionary = {}
var _multi: Dictionary = {}
var _trees: Dictionary = {}
var _decay: Array[Dictionary] = []
var _body: StaticBody3D
var _box: BoxShape3D
var _crack: MeshInstance3D
var _crack_mat: ShaderMaterial
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("block_world")
	_generate()


func _process(delta: float) -> void:
	if _decay.is_empty():
		return
	var finished: Array[Dictionary] = []
	for entry in _decay:
		entry["t"] = float(entry["t"]) + delta / 0.9
		var tree: Dictionary = _trees[int(entry["tree"])]
		var scale_value := clampf(1.0 - float(entry["t"]), 0.02, 1.0)
		for cell in tree["leaves"]:
			if not _cells.has(cell):
				continue
			var data: Dictionary = _cells[cell]
			var multi = _multi.get(data["type"])
			if multi == null:
				continue
			var basis := Basis().scaled(Vector3(scale_value, scale_value, scale_value))
			multi["mm"].set_instance_transform(int(data["instance"]), Transform3D(basis, _cell_center(cell)))
		if float(entry["t"]) >= 1.0:
			for cell in tree["leaves"]:
				if _cells.has(cell):
					_spawn_particles(_cell_center(cell), BlockTypes.get_def(BlockTypes.LEAVES)["color"], 4, 0.09, 1.8)
					_remove_cell(cell)
			finished.append(entry)
	for entry in finished:
		_decay.erase(entry)


# ------------------------------------------------------------------ geração

func _generate() -> void:
	_rng.seed = world_seed

	_body = StaticBody3D.new()
	_body.name = "BlockCollision"
	_body.collision_layer = 1
	_body.collision_mask = 0
	add_child(_body)

	_box = BoxShape3D.new()
	_box.size = Vector3.ONE

	var half := world_size / 2
	for x in range(-half, half):
		for z in range(-half, half):
			var roll := _rng.randf()
			var type := BlockTypes.GRASS
			if roll < 0.06:
				type = BlockTypes.DIRT
			elif roll < 0.09:
				type = BlockTypes.STONE
			_add_cell(Vector3i(x, -1, z), type)

	_generate_rocks()
	_generate_trees()
	_build_rendering()
	_create_crack_overlay()


func _generate_rocks() -> void:
	var spots: Array[Vector3i] = [
		Vector3i(-9, 0, -14),
		Vector3i(11, 0, -12),
		Vector3i(14, 0, 6),
		Vector3i(-15, 0, -3),
		Vector3i(3, 0, -16)
	]
	for spot in spots:
		_add_cell(spot, BlockTypes.STONE)
		if _rng.randf() < 0.8:
			_add_cell(spot + Vector3i(1, 0, 0), BlockTypes.STONE)
		if _rng.randf() < 0.6:
			_add_cell(spot + Vector3i(0, 0, 1), BlockTypes.STONE)
		if _rng.randf() < 0.45:
			_add_cell(spot + Vector3i(0, 1, 0), BlockTypes.STONE)


func _generate_trees() -> void:
	var spots: Array[Vector3i] = [
		Vector3i(-6, 0, 2),
		Vector3i(7, 0, -1),
		Vector3i(-11, 0, -10),
		Vector3i(12, 0, 9),
		Vector3i(-14, 0, 12)
	]
	var heights := [4, 3, 4, 3, 4]
	for i in range(spots.size()):
		_build_tree(spots[i], heights[i])


func _build_tree(base: Vector3i, height: int) -> void:
	var tree_id := _trees.size()
	var logs: Array[Vector3i] = []
	var leaves: Array[Vector3i] = []

	for i in range(height):
		var cell := base + Vector3i(0, i, 0)
		if _add_cell(cell, BlockTypes.WOOD, tree_id):
			logs.append(cell)

	var top_y := base.y + height
	for dy in range(2):
		var y := top_y - 1 + dy
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				if dx == 0 and dz == 0 and dy == 0:
					continue
				if dy == 0 and abs(dx) == 1 and abs(dz) == 1 and _rng.randf() < 0.6:
					continue
				var cell := Vector3i(base.x + dx, y, base.z + dz)
				if _add_cell(cell, BlockTypes.LEAVES, tree_id):
					leaves.append(cell)

	for offset: Vector3i in [Vector3i.ZERO, Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
		var cell := Vector3i(base.x, top_y + 1, base.z) + offset
		if _add_cell(cell, BlockTypes.LEAVES, tree_id):
			leaves.append(cell)

	_trees[tree_id] = {"logs": logs, "leaves": leaves, "base": base, "decaying": false}


func _add_cell(cell: Vector3i, type: String, tree_id: int = -1) -> bool:
	if _cells.has(cell):
		return false

	_cells[cell] = {
		"type": type,
		"damage": 0.0,
		"tree": tree_id,
		"instance": -1,
		"tint": _rng.randf_range(0.9, 1.05)
	}

	var shape := CollisionShape3D.new()
	shape.shape = _box
	shape.position = _cell_center(cell)
	shape.set_meta("cell", cell)
	_body.add_child(shape)
	_shapes[cell] = shape
	return true


func _build_rendering() -> void:
	var counts := {}
	for cell in _cells:
		var type: String = _cells[cell]["type"]
		counts[type] = int(counts.get(type, 0)) + 1

	for type in counts:
		var def := BlockTypes.get_def(type)
		var mesh := BoxMesh.new()
		mesh.size = Vector3.ONE
		var material := StandardMaterial3D.new()
		material.albedo_color = def["color"]
		material.vertex_color_use_as_albedo = true
		material.roughness = 1.0
		material.metallic = 0.0
		mesh.material = material

		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = mesh
		multimesh.instance_count = int(counts[type])

		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Blocks_" + type
		mmi.multimesh = multimesh
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if type in [BlockTypes.WOOD, BlockTypes.LEAVES] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		_multi[type] = {"mm": multimesh, "mmi": mmi, "next": 0}

	for cell in _cells:
		var data: Dictionary = _cells[cell]
		var multi = _multi[data["type"]]
		var index := int(multi["next"])
		multi["next"] = index + 1
		data["instance"] = index
		var tint := float(data["tint"])
		multi["mm"].set_instance_transform(index, Transform3D(Basis(), _cell_center(cell)))
		multi["mm"].set_instance_color(index, Color(tint, tint, tint))


func _create_crack_overlay() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.015, 1.015, 1.015)
	var material := StandardMaterial3D.new()
	var shader := CRACK_SHADER as Shader
	if shader != null:
		var shader_material := ShaderMaterial.new()
		shader_material.shader = shader
		_crack_mat = shader_material
	else:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = Color(0.05, 0.04, 0.03, 0.5)
		mesh.material = material

	_crack = MeshInstance3D.new()
	_crack.name = "CrackOverlay"
	_crack.mesh = mesh
	_crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _crack_mat != null:
		_crack.material_override = _crack_mat
	_crack.visible = false
	add_child(_crack)


# ------------------------------------------------------------------ mineração

func has_cell(cell: Vector3i) -> bool:
	return _cells.has(cell)


func get_block_type(cell: Vector3i) -> String:
	if not _cells.has(cell):
		return ""
	return str(_cells[cell]["type"])


func get_damage(cell: Vector3i) -> float:
	if not _cells.has(cell):
		return 0.0
	return float(_cells[cell]["damage"])


func mine_cell(cell: Vector3i, delta: float) -> Dictionary:
	if not _cells.has(cell):
		return {}
	if is_protected(cell):
		return {"protected": true}

	var data: Dictionary = _cells[cell]
	var def := BlockTypes.get_def(str(data["type"]))
	var hardness := maxf(0.1, float(def["hardness"]))
	data["damage"] = float(data["damage"]) + delta / hardness
	_update_block_tint(cell)
	emit_signal("block_progress", cell, float(data["damage"]))

	if float(data["damage"]) < 1.0:
		return {"progress": float(data["damage"])}
	return _break_cell(cell)


func _break_cell(cell: Vector3i) -> Dictionary:
	var data: Dictionary = _cells[cell]
	var block_type: String = str(data["type"])
	var def := BlockTypes.get_def(block_type)
	var drop_id: String = str(def["drop"])
	var amount := int(def["drop_amount"])
	var tree_id := int(data["tree"])
	var center := _cell_center(cell)

	if drop_id != "" and not Inventory.can_add_item(drop_id, amount):
		data["damage"] = 0.9
		_update_block_tint(cell)
		return {"full": true, "drop": drop_id}

	_spawn_particles(center, def["color"], 14, 0.13, 3.5)
	_remove_cell(cell)

	if drop_id != "":
		Inventory.add_item(drop_id, amount)
	Sfx.play_3d(self, "break", center, -3.0)

	if tree_id >= 0:
		_on_tree_block_broken(tree_id, cell)

	emit_signal("block_broken", cell, block_type, drop_id, amount)
	return {"broken": true, "drop": drop_id, "amount": amount}


func _update_block_tint(cell: Vector3i) -> void:
	if not _cells.has(cell):
		return
	var data: Dictionary = _cells[cell]
	var multi = _multi.get(data["type"])
	if multi == null:
		return
	var shade := float(data["tint"]) * (1.0 - clampf(float(data["damage"]), 0.0, 1.0) * 0.5)
	multi["mm"].set_instance_color(int(data["instance"]), Color(shade, shade, shade))


func _remove_cell(cell: Vector3i) -> void:
	if not _cells.has(cell):
		return
	var data: Dictionary = _cells[cell]
	var multi = _multi.get(data["type"])
	if multi != null:
		var basis := Basis().scaled(Vector3(HIDDEN_SCALE, HIDDEN_SCALE, HIDDEN_SCALE))
		multi["mm"].set_instance_transform(int(data["instance"]), Transform3D(basis, _cell_center(cell)))
	if _shapes.has(cell):
		var shape: CollisionShape3D = _shapes[cell]
		shape.set_deferred("disabled", true)
		shape.queue_free()
		_shapes.erase(cell)
	_cells.erase(cell)


func _on_tree_block_broken(tree_id: int, cell: Vector3i) -> void:
	if not _trees.has(tree_id):
		return
	var tree: Dictionary = _trees[tree_id]
	var logs: Array = tree["logs"]
	logs.erase(cell)
	if logs.is_empty() and not bool(tree.get("decaying", false)):
		tree["decaying"] = true
		_decay.append({"tree": tree_id, "t": 0.0})


func is_protected(cell: Vector3i) -> bool:
	if not _cells.has(cell):
		return true
	if bool(_cells[cell].get("protected", false)):
		return true

	var space := get_world_3d().direct_space_state
	if space == null:
		return false
	var query := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.35
	query.shape = sphere
	query.transform = Transform3D(Basis(), _cell_center(cell) + Vector3(0.0, 0.55, 0.0))
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.exclude = [_body.get_rid()]
	var hits := space.intersect_shape(query, 8)
	for hit in hits:
		var collider = hit.get("collider")
		if collider != null and collider.is_in_group("protected_above"):
			return true
	return false


func get_cell_from_shape(body: Node, shape_index: int) -> Vector3i:
	if body != _body:
		return INVALID_CELL
	var owner_id := _body.shape_find_owner(shape_index)
	if owner_id < 0:
		return INVALID_CELL
	var owner_node := _body.shape_owner_get_owner(owner_id)
	if owner_node == null or not owner_node.has_meta("cell"):
		return INVALID_CELL
	return owner_node.get_meta("cell")


func show_crack(cell: Vector3i, damage: float) -> void:
	if _crack == null:
		return
	_crack.visible = true
	_crack.position = _cell_center(cell)
	if _crack_mat != null:
		_crack_mat.set_shader_parameter("damage", clampf(damage, 0.0, 1.0))


func hide_crack() -> void:
	if _crack != null:
		_crack.visible = false


func spawn_hit_particles(cell: Vector3i) -> void:
	if not _cells.has(cell):
		return
	var def := BlockTypes.get_def(str(_cells[cell]["type"]))
	_spawn_particles(_cell_center(cell), def["color"], 4, 0.07, 1.6)


func cell_from_world(position: Vector3) -> Vector3i:
	return Vector3i(floori(position.x), floori(position.y), floori(position.z))


func get_cell_center(cell: Vector3i) -> Vector3:
	return _cell_center(cell)


func _cell_center(cell: Vector3i) -> Vector3:
	return Vector3(float(cell.x) + 0.5, float(cell.y) + 0.5, float(cell.z) + 0.5)


func _spawn_particles(center: Vector3, color: Color, amount: int, size: float, speed: float) -> void:
	var particles := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	mesh.material = material

	particles.mesh = mesh
	particles.amount = amount
	particles.lifetime = 0.75
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.35
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.initial_velocity_min = speed * 0.4
	particles.initial_velocity_max = speed
	particles.gravity = Vector3(0.0, -9.8, 0.0)
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.3
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	add_child(particles)
	particles.position = center
	particles.emitting = true
	_free_later(particles, 1.6)


func _free_later(node: Node, seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
	if is_instance_valid(node):
		node.queue_free()
