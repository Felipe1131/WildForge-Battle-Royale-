extends CharacterBody3D

@export var max_hp := 80
@export var shoot_interval := 2.6
@export var shoot_range := 26.0

const ARROW_SCENE := preload("res://scenes/arrow.tscn")

var hp := 80
var shoot_timer := 1.5
var is_defeated := false
var respawn_timer := 0.0
var spawn_position: Vector3
var hit_flash_timer := 0.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var bow_muzzle: Marker3D = $Body/RightArm/Bow/BowMuzzle
@onready var hp_label: Label3D = $HPLabel
@onready var body_root: Node3D = $Body
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var torso_mesh: MeshInstance3D = $Body/Torso


func _ready() -> void:
	add_to_group("damageable")
	add_to_group("protected_above")
	spawn_position = global_position
	hp = max_hp
	_update_hp_label()


func _physics_process(delta: float) -> void:
	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		if hit_flash_timer <= 0.0:
			var mat := torso_mesh.get_surface_override_material(0) as StandardMaterial3D
			if mat:
				mat.albedo_color = Color(0.18, 0.45, 0.82)

	if is_defeated:
		respawn_timer -= delta
		if respawn_timer <= 0.0:
			_respawn()
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
	velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
	move_and_slide()

	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or player.is_dead:
		return

	var to_player := player.global_position - global_position
	var flat_dir := Vector3(to_player.x, 0.0, to_player.z)
	if flat_dir.length() > 0.1:
		var target_angle := atan2(-flat_dir.x, -flat_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, delta * 5.0)

	if to_player.length() <= shoot_range:
		shoot_timer -= delta
		if shoot_timer <= 0.0:
			shoot_timer = shoot_interval
			_shoot_arrow(player)


func _shoot_arrow(player: Node3D) -> void:
	var arrow := ARROW_SCENE.instantiate() as Area3D
	get_tree().current_scene.add_child(arrow)
	arrow.global_position = bow_muzzle.global_position
	var target_pos: Vector3 = player.global_position + Vector3(0.0, 1.15, 0.0)
	var dir: Vector3 = (target_pos - arrow.global_position).normalized()
	arrow.call("setup", dir, self)


func take_damage(amount: int, from_pos: Vector3) -> void:
	if is_defeated:
		return

	hp = maxi(hp - amount, 0)
	_update_hp_label()

	# Knockback leve
	var kb_dir := (global_position - from_pos)
	kb_dir.y = 0.0
	if kb_dir.length_squared() > 0.001:
		kb_dir = kb_dir.normalized()
		velocity.x = kb_dir.x * 5.5
		velocity.z = kb_dir.z * 5.5
		velocity.y = 2.2

	# Flash vermelho no tronco
	var mat := torso_mesh.get_surface_override_material(0) as StandardMaterial3D
	if mat:
		mat.albedo_color = Color(0.95, 0.2, 0.2)
		hit_flash_timer = 0.18

	if hp <= 0:
		is_defeated = true
		respawn_timer = 5.0
		body_root.visible = false
		collider.disabled = true
		hp_label.text = "Derrotado (renascendo...)"


func _respawn() -> void:
	is_defeated = false
	global_position = spawn_position
	velocity = Vector3.ZERO
	hp = max_hp
	shoot_timer = 1.5
	body_root.visible = true
	collider.disabled = false
	_update_hp_label()


func _update_hp_label() -> void:
	hp_label.text = "Arqueiro: %d / %d HP" % [hp, max_hp]
