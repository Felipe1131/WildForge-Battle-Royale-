extends MeshInstance3D

var _material: StandardMaterial3D
var _alpha := 0.0


func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build()
	visible = false


func _process(delta: float) -> void:
	if _alpha > 0.0:
		_alpha = maxf(_alpha - delta * 4.5, 0.0)
		if _material != null:
			_material.albedo_color.a = _alpha
		if _alpha <= 0.0:
			visible = false


func _build() -> void:
	var arc_mesh := ArrayMesh.new()
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var segments := 20
	var inner := 0.55
	var outer := 1.5
	var start := deg_to_rad(-78.0)
	var end := deg_to_rad(78.0)

	for i in range(segments + 1):
		var angle := lerpf(start, end, float(i) / float(segments))
		var direction := Vector3(sin(angle), 0.0, -cos(angle))
		vertices.append(direction * inner)
		vertices.append(direction * outer)

	for i in range(segments):
		var base := i * 2
		indices.append_array([base, base + 1, base + 2, base + 1, base + 3, base + 2])

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	arc_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	_material.disable_receive_shadows = true
	arc_mesh.surface_set_material(0, _material)
	mesh = arc_mesh


func flash(color: Color, strength: float = 1.0) -> void:
	if _material == null:
		return
	_material.albedo_color = Color(color.r, color.g, color.b, 0.7 * strength)
	_alpha = 0.7 * strength
	visible = true
