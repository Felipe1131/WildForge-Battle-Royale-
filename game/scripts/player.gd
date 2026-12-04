extends CharacterBody3D

signal hp_changed(current_hp: int, max_hp: int)
signal player_died
signal status_message(text: String)
signal interact_prompt(text: String)
signal flash_effect(color: Color)
signal camera_mode_changed(third_person: bool)

@export var walk_speed := 6.0
@export var jump_velocity := 5.2
@export var mouse_sensitivity := 0.0025
@export var max_hp := 100
@export var mining_range := 4.3
@export var attack_range := 2.8
@export var dash_speed := 21.0
@export var dash_duration := 0.18
@export var dash_cooldown := 1.8
@export var third_person_distance := 4.2

const ATTACK_DATA := [
	{"windup": 0.10, "active": 0.10, "recover": 0.20, "damage": 14, "side": -1.0},
	{"windup": 0.09, "active": 0.10, "recover": 0.20, "damage": 14, "side": 1.0},
	{"windup": 0.16, "active": 0.12, "recover": 0.30, "damage": 26, "side": 0.0}
]

var hp := 100
var is_dead := false
var inventory_open := false
var third_person := false

var attack_state := 0  # 0 idle, 1 windup, 2 active, 3 recover
var attack_index := 0
var attack_timer := 0.0
var attack_hit_done := false
var attack_queued := false

var mining_cell := Vector3i(999999, 999999, 999999)
var mining_active := false
var mining_tick := 0.0
var mining_message_cd := 0.0

var dash_time := 0.0
var dash_cd := 0.0
var dash_dir := Vector3.FORWARD

var cam_distance := 4.2
var shake_time := 0.0
var shake_total := 0.0
var shake_strength := 0.0

var walk_phase := 0.0
var base_hand_pos := Vector3.ZERO
var base_hand_rot := Vector3.ZERO

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var tp_pivot: Node3D = $Head/ThirdPersonPivot
@onready var tp_camera: Camera3D = $Head/ThirdPersonPivot/ThirdPersonCamera
@onready var interact_ray: RayCast3D = $Head/InteractRay
@onready var mine_ray: RayCast3D = $Head/MineRay
@onready var fp_rig: Node3D = $Head/FirstPersonRig
@onready var hand_pivot: Node3D = $Head/FirstPersonRig/HandPivot

@onready var body_root: Node3D = $Body
@onready var torso: MeshInstance3D = $Body/Torso
@onready var left_arm: Node3D = $Body/LeftArmPivot
@onready var right_arm: Node3D = $Body/RightArmPivot
@onready var left_leg: Node3D = $Body/LeftLegPivot
@onready var right_leg: Node3D = $Body/RightLegPivot

@onready var fp_sword: Node3D = $Head/FirstPersonRig/HandPivot/HeldItem/SwordModel
@onready var fp_elixir: Node3D = $Head/FirstPersonRig/HandPivot/HeldItem/ElixirModel
@onready var fp_fungo: Node3D = $Head/FirstPersonRig/HandPivot/HeldItem/FungoModel
@onready var fp_essencia: Node3D = $Head/FirstPersonRig/HandPivot/HeldItem/EssenciaModel
@onready var tp_sword: Node3D = $Body/RightArmPivot/RightHand/SwordHolder/SwordModel

@onready var dash_particles: CPUParticles3D = $DashParticles
@onready var swing_arc: MeshInstance3D = $SwingArc

var _world: BlockWorld = null


func _ready() -> void:
	add_to_group("player")
	hp = max_hp

	# Ajuste visual: espada apontando para frente na mão direita (3ª pessoa)
	# e mão de 1ª pessoa menor/afastada para não tapar a mineração.
	tp_sword.rotation = Vector3(deg_to_rad(-10.0), 0.0, deg_to_rad(-115.0))
	tp_sword.scale = Vector3(1.1, 1.1, 1.1)
	fp_sword.rotation = Vector3(deg_to_rad(-8.0), deg_to_rad(-14.0), deg_to_rad(-18.0))
	fp_sword.scale = Vector3(0.82, 0.82, 0.82)
	hand_pivot.position = Vector3(0.4, -0.33, -0.52)
	hand_pivot.scale = Vector3(0.84, 0.84, 0.84)

	base_hand_pos = hand_pivot.position
	base_hand_rot = hand_pivot.rotation
	mine_ray.add_exception(self)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	Inventory.inventory_changed.connect(_update_held_item_visual)
	Inventory.slot_selected.connect(_on_slot_selected)
	_update_held_item_visual()
	_apply_camera_mode()
	hp_changed.emit(hp, max_hp)


func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
			Inventory.reset_starter_items()
			get_tree().reload_current_scene()
		return

	if inventory_open:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("toggle_camera") or event.keycode == KEY_F3:
			_toggle_camera()
			return
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			Inventory.select_slot(event.keycode - KEY_1)

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			var prev := (Inventory.selected_slot - 1 + Inventory.HOTBAR_SIZE) % Inventory.HOTBAR_SIZE
			Inventory.select_slot(prev)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var next := (Inventory.selected_slot + 1) % Inventory.HOTBAR_SIZE
			Inventory.select_slot(next)

	if event.is_action_pressed("use_item"):
		_use_selected_item()


func set_inventory_open(open: bool) -> void:
	inventory_open = open
	if open:
		_stop_mining()
		attack_state = 0
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	if dash_cd > 0.0:
		dash_cd -= delta
	if mining_message_cd > 0.0:
		mining_message_cd -= delta
	if attack_state != 0:
		_advance_attack(delta)

	if is_dead:
		_update_body_animation(delta)
		_update_first_person_animation(delta)
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if inventory_open:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 2.0)
		move_and_slide()
		_stop_mining()
		interact_prompt.emit("")
		_update_third_person_camera(delta)
		_update_body_animation(delta)
		_update_first_person_animation(delta)
		return

	if Input.is_action_just_pressed("dash") and dash_cd <= 0.0 and dash_time <= 0.0:
		_start_dash()

	if dash_time > 0.0:
		dash_time -= delta
		velocity.x = dash_dir.x * dash_speed
		velocity.z = dash_dir.z * dash_speed
		move_and_slide()
		_stop_mining()
		_check_interact_prompt()
		if dash_time <= 0.0:
			dash_particles.emitting = false
			velocity.x = dash_dir.x * walk_speed * 1.15
			velocity.z = dash_dir.z * walk_speed * 1.15
		_update_third_person_camera(delta)
		_update_body_animation(delta)
		_update_first_person_animation(delta)
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 2.0)

	move_and_slide()

	if Input.is_action_just_pressed("attack"):
		if _try_collect_looking_at():
			pass
		elif not _aiming_at_block():
			_try_start_attack()

	_update_mining(delta)
	_check_interact_prompt()
	_update_third_person_camera(delta)
	_update_body_animation(delta)
	_update_first_person_animation(delta)


func _process(delta: float) -> void:
	_update_shake(delta)
	var target_fov := 82.0 if dash_time > 0.0 else 75.0
	camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 8.0, 0.0, 1.0))
	tp_camera.fov = lerpf(tp_camera.fov, target_fov, clampf(delta * 8.0, 0.0, 1.0))


# ------------------------------------------------------------------ câmera

func _toggle_camera() -> void:
	third_person = not third_person
	_apply_camera_mode()
	camera_mode_changed.emit(third_person)
	status_message.emit("Câmera: terceira pessoa (F3)" if third_person else "Câmera: primeira pessoa (F3)")


func _apply_camera_mode() -> void:
	camera.current = not third_person
	tp_camera.current = third_person
	body_root.visible = third_person
	fp_rig.visible = not third_person
	cam_distance = third_person_distance
	tp_camera.position = Vector3(0.0, 0.0, cam_distance)


func _update_third_person_camera(delta: float) -> void:
	if not third_person:
		return
	var from := head.global_position
	var back := head.global_transform.basis.z.normalized()
	var to := from + back * third_person_distance
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	var desired := third_person_distance
	if not hit.is_empty():
		desired = maxf(0.8, from.distance_to(hit["position"]) - 0.25)
	cam_distance = lerpf(cam_distance, desired, clampf(delta * 14.0, 0.0, 1.0))
	tp_camera.position = Vector3(0.0, 0.0, cam_distance)


func _shake(strength: float, duration: float) -> void:
	shake_strength = maxf(shake_strength, strength)
	shake_time = maxf(shake_time, duration)
	shake_total = maxf(shake_total, duration)


func _update_shake(delta: float) -> void:
	if shake_time > 0.0:
		shake_time = maxf(shake_time - delta, 0.0)
		var k := shake_strength * (shake_time / maxf(shake_total, 0.001))
		var offset := Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * k
		camera.rotation = offset
		tp_camera.rotation = offset
		if shake_time <= 0.0:
			shake_strength = 0.0
	else:
		camera.rotation = Vector3.ZERO
		tp_camera.rotation = Vector3.ZERO


# ------------------------------------------------------------------ dash

func _start_dash() -> void:
	# Dash sempre para frente, na direção em que o personagem/câmera está olhando.
	var dir := -transform.basis.z
	dir.y = 0.0
	if dir.length() < 0.1:
		dir = Vector3.FORWARD
	dash_dir = dir.normalized()
	dash_time = dash_duration
	dash_cd = dash_cooldown
	dash_particles.restart()
	dash_particles.emitting = true
	_shake(0.05, 0.1)
	Sfx.play_3d(self, "dash", global_position, -4.0)


# ------------------------------------------------------------------ mineração

func _aiming_at_block() -> bool:
	mine_ray.force_raycast_update()
	if not mine_ray.is_colliding():
		return false
	var collider := mine_ray.get_collider()
	var world := _world_from(collider)
	if world == null:
		return false
	return mine_ray.get_collision_point().distance_to(mine_ray.global_position) <= mining_range + 0.4


func _world_from(node: Node) -> BlockWorld:
	if node == null:
		return null
	if node is BlockWorld:
		return node
	var parent := node.get_parent()
	if parent is BlockWorld:
		return parent
	return null


func _get_world() -> BlockWorld:
	if _world == null or not is_instance_valid(_world):
		_world = get_tree().get_first_node_in_group("block_world") as BlockWorld
	return _world


func _update_mining(delta: float) -> void:
	var holding := Input.is_action_pressed("attack")
	if not holding or dash_time > 0.0 or attack_state != 0 or inventory_open or is_dead:
		_stop_mining()
		return

	mine_ray.force_raycast_update()
	if not mine_ray.is_colliding():
		_stop_mining()
		return

	var collider := mine_ray.get_collider()
	var world := _world_from(collider)
	if world == null:
		_stop_mining()
		return

	var cell := world.get_cell_from_shape(collider, mine_ray.get_collider_shape())
	if cell == BlockWorld.INVALID_CELL:
		_stop_mining()
		return
	if mine_ray.get_collision_point().distance_to(mine_ray.global_position) > mining_range:
		_stop_mining()
		return

	if world.is_protected(cell):
		_stop_mining()
		if mining_message_cd <= 0.0:
			mining_message_cd = 1.2
			status_message.emit("Estrutura importante acima: não é possível quebrar.")
		return

	if mining_cell != cell:
		mining_cell = cell
		mining_tick = 0.0
	mining_active = true

	var result := world.mine_cell(cell, delta)

	mining_tick -= delta
	if mining_tick <= 0.0:
		mining_tick = 0.3
		world.spawn_hit_particles(cell)
		Sfx.play_3d(self, "swing", world.get_cell_center(cell), -12.0)
		_shake(0.03, 0.05)

	if result.has("broken"):
		var drop_id := str(result.get("drop", ""))
		if drop_id != "":
			var info := Inventory.get_item_info(drop_id)
			status_message.emit("+%d %s" % [int(result.get("amount", 1)), info.get("name", drop_id)])
		world.hide_crack()
		mining_cell = BlockWorld.INVALID_CELL
		mining_active = false
	elif result.has("full"):
		status_message.emit("Inventário cheio! Não dá para guardar %s." % Inventory.get_item_info(str(result.get("drop", ""))).get("name", "o recurso"))
		_stop_mining()
	elif result.has("progress"):
		world.show_crack(cell, float(result["progress"]))


func _stop_mining() -> void:
	if mining_active:
		var world := _get_world()
		if world != null:
			world.hide_crack()
	mining_active = false
	mining_cell = BlockWorld.INVALID_CELL


# ------------------------------------------------------------------ combate

func _try_start_attack() -> void:
	if attack_state == 0:
		_begin_attack(0)
	elif attack_state >= 2:
		attack_queued = true


func _begin_attack(index: int) -> void:
	attack_index = index
	attack_state = 1
	attack_timer = 0.0
	attack_hit_done = false
	attack_queued = false
	_stop_mining()
	swing_arc.rotation = Vector3(
		deg_to_rad(-70.0) if index == 2 else 0.0,
		deg_to_rad([-35.0, 35.0, 0.0][index]),
		0.0
	)
	Sfx.play_3d(self, "swing", global_position + Vector3(0.0, 1.2, 0.0), -8.0)


func _advance_attack(delta: float) -> void:
	var data: Dictionary = ATTACK_DATA[attack_index]
	attack_timer += delta

	if attack_state == 1 and attack_timer >= float(data["windup"]):
		attack_state = 2
		attack_timer = 0.0
		_do_attack_hit()
	elif attack_state == 2 and attack_timer >= float(data["active"]):
		attack_state = 3
		attack_timer = 0.0
	elif attack_state == 3 and attack_timer >= float(data["recover"]):
		if attack_queued and not is_dead:
			_begin_attack((attack_index + 1) % ATTACK_DATA.size())
		else:
			attack_state = 0
			attack_timer = 0.0


func _do_attack_hit() -> void:
	if attack_hit_done:
		return
	attack_hit_done = true

	var data: Dictionary = ATTACK_DATA[attack_index]
	var damage := int(data["damage"])
	var space := get_world_3d().direct_space_state
	if space == null:
		return

	var sphere := SphereShape3D.new()
	sphere.radius = 1.25
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform = Transform3D(Basis(), global_position + Vector3(0.0, 1.1, 0.0) - global_transform.basis.z * 1.4)
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]

	var hits := space.intersect_shape(query, 12)
	var hit_any := false
	var already_hit := {}
	for hit in hits:
		var collider = hit.get("collider")
		if collider == null or already_hit.has(collider.get_instance_id()):
			continue
		if collider.is_in_group("damageable") and collider.has_method("take_damage"):
			already_hit[collider.get_instance_id()] = true
			collider.take_damage(damage, global_position)
			_spawn_impact(collider.global_position + Vector3(0.0, 1.1, 0.0), Color(1.0, 0.82, 0.3))
			hit_any = true

	if hit_any:
		swing_arc.flash(Color(1.0, 0.82, 0.28), 1.15)
		_shake(0.12, 0.16)
		Sfx.play_3d(self, "hit", global_position + Vector3(0.0, 1.1, 0.0), -3.0)
	else:
		swing_arc.flash(Color(0.82, 0.9, 1.0), 0.85)


func _spawn_impact(position: Vector3, color: Color) -> void:
	var particles := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.06, 0.06, 0.06)
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 2.0
	mesh.material = material

	particles.mesh = mesh
	particles.amount = 16
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.lifetime = 0.45
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.initial_velocity_min = 2.0
	particles.initial_velocity_max = 6.0
	particles.gravity = Vector3(0.0, -9.8, 0.0)
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var host: Node = get_tree().current_scene
	if host == null:
		host = self
	host.add_child(particles)
	particles.global_position = position
	particles.emitting = true
	_free_later(particles, 0.9)


func _use_selected_item() -> void:
	var selected := Inventory.get_selected_item()
	if selected.is_empty():
		return
	if selected["id"] != "elixir_vital":
		return
	if hp >= max_hp:
		status_message.emit("Sua vida já está cheia (%d/%d HP)!" % [hp, max_hp])
		return
	var info := Inventory.get_item_info("elixir_vital")
	var heal_amount := int(info.get("heal", 15))
	hp = mini(hp + heal_amount, max_hp)
	Inventory.consume_selected_item()
	hp_changed.emit(hp, max_hp)
	flash_effect.emit(Color(0.15, 0.95, 0.45, 0.28))
	status_message.emit("+%d HP recuperado com Elixir Vital!" % heal_amount)


# ------------------------------------------------------------------ dano / coleta

func take_damage(amount: int) -> void:
	if is_dead:
		return
	hp = maxi(hp - amount, 0)
	hp_changed.emit(hp, max_hp)
	flash_effect.emit(Color(0.95, 0.1, 0.1, 0.35))
	status_message.emit("Você recebeu %d de dano! (%d/%d HP)" % [amount, hp, max_hp])
	_shake(0.08, 0.14)
	Sfx.play_3d(self, "hurt", global_position + Vector3(0.0, 1.2, 0.0), -6.0)

	if hp <= 0:
		is_dead = true
		_stop_mining()
		attack_state = 0
		dash_time = 0.0
		dash_particles.emitting = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		player_died.emit()


func _check_interact_prompt() -> void:
	if interact_ray.is_colliding():
		var collider := interact_ray.get_collider()
		if collider and collider.has_method("get_prompt_text"):
			interact_prompt.emit(collider.get_prompt_text())
			return
	interact_prompt.emit("")


func _try_collect_looking_at() -> bool:
	if interact_ray.is_colliding():
		var collider := interact_ray.get_collider()
		if collider and collider.has_method("collect"):
			var msg: String = collider.collect()
			if msg != "":
				status_message.emit(msg)
			return true
	return false


# ------------------------------------------------------------------ animação

func _attack_total_time() -> float:
	var data: Dictionary = ATTACK_DATA[attack_index]
	return float(data["windup"]) + float(data["active"]) + float(data["recover"])


func _attack_progress() -> float:
	var data: Dictionary = ATTACK_DATA[attack_index]
	var elapsed := attack_timer
	if attack_state == 2:
		elapsed += float(data["windup"])
	elif attack_state == 3:
		elapsed += float(data["windup"]) + float(data["active"])
	return clampf(elapsed / maxf(_attack_total_time(), 0.001), 0.0, 1.0)


func _update_body_animation(delta: float) -> void:
	if not third_person:
		return

	var speed := Vector2(velocity.x, velocity.z).length()
	var moving := speed > 0.4 and is_on_floor() and not inventory_open
	if moving:
		walk_phase += delta * (5.5 + speed * 0.9)
	var stride := sin(walk_phase) * clampf(speed / walk_speed, 0.0, 1.0) * 0.6

	var left_leg_target := stride
	var right_leg_target := -stride
	var left_arm_target := -stride * 0.75
	var right_arm_target := stride * 0.75
	var torso_twist := 0.0
	var lean := 0.0

	if dash_time > 0.0:
		lean = -0.38
		left_leg_target = 0.7
		right_leg_target = -0.5

	if attack_state != 0:
		var data: Dictionary = ATTACK_DATA[attack_index]
		var side := float(data["side"])
		if attack_state == 1:
			var p := clampf(attack_timer / maxf(float(data["windup"]), 0.001), 0.0, 1.0)
			right_arm_target = lerpf(0.0, -2.0, p)
			torso_twist = lerpf(0.0, 0.5 * side, p)
			lean = lerpf(0.0, 0.12, p)
		elif attack_state == 2:
			var p := clampf(attack_timer / maxf(float(data["active"]), 0.001), 0.0, 1.0)
			right_arm_target = lerpf(-2.0, 1.4, p)
			torso_twist = lerpf(0.5 * side, -0.55 * side, p)
			lean = 0.18
		else:
			var p := clampf(attack_timer / maxf(float(data["recover"]), 0.001), 0.0, 1.0)
			right_arm_target = lerpf(1.4, 0.0, p)
			torso_twist = lerpf(-0.55 * side, 0.0, p)
			lean = lerpf(0.18, 0.0, p)
	elif mining_active:
		var t := Time.get_ticks_msec() * 0.018
		right_arm_target = -0.9 + sin(t) * 0.85
		torso_twist = -0.12
		lean = 0.1

	left_leg.rotation.x = lerp_angle(left_leg.rotation.x, left_leg_target, clampf(delta * 12.0, 0.0, 1.0))
	right_leg.rotation.x = lerp_angle(right_leg.rotation.x, right_leg_target, clampf(delta * 12.0, 0.0, 1.0))
	left_arm.rotation.x = lerp_angle(left_arm.rotation.x, left_arm_target, clampf(delta * 14.0, 0.0, 1.0))
	right_arm.rotation.x = lerp_angle(right_arm.rotation.x, right_arm_target, clampf(delta * 18.0, 0.0, 1.0))
	right_arm.rotation.z = lerp_angle(right_arm.rotation.z, -torso_twist * 0.4, clampf(delta * 14.0, 0.0, 1.0))
	body_root.rotation.y = lerp_angle(body_root.rotation.y, torso_twist, clampf(delta * 14.0, 0.0, 1.0))
	body_root.rotation.x = lerp_angle(body_root.rotation.x, lean, clampf(delta * 10.0, 0.0, 1.0))


func _update_first_person_animation(delta: float) -> void:
	if third_person:
		return

	var target_rot := base_hand_rot
	var target_pos := base_hand_pos

	if attack_state != 0:
		var p := _attack_progress()
		var side := float(ATTACK_DATA[attack_index]["side"])
		var swing := sin(p * PI)
		target_rot += Vector3(-swing * 1.1, swing * 0.5 * side, swing * 0.4 * side)
		target_pos += Vector3(0.0, -swing * 0.06, -swing * 0.16)
	elif mining_active:
		var s := absf(sin(Time.get_ticks_msec() * 0.02))
		target_rot += Vector3(-s * 0.95, 0.0, 0.0)
		target_pos += Vector3(0.0, -s * 0.05, -s * 0.1)
	else:
		var speed := Vector2(velocity.x, velocity.z).length()
		if speed > 0.5 and is_on_floor():
			var t := Time.get_ticks_msec() * 0.008
			target_pos += Vector3(cos(t) * 0.015, absf(sin(t)) * 0.02, 0.0)

	hand_pivot.rotation = hand_pivot.rotation.lerp(target_rot, clampf(delta * 22.0, 0.0, 1.0))
	hand_pivot.position = hand_pivot.position.lerp(target_pos, clampf(delta * 22.0, 0.0, 1.0))


func _on_slot_selected(_index: int) -> void:
	_update_held_item_visual()


func _update_held_item_visual() -> void:
	if not is_inside_tree():
		return

	var selected := Inventory.get_selected_item()
	var item_id := ""
	if not selected.is_empty():
		item_id = str(selected["id"])

	fp_sword.visible = item_id == "wooden_sword"
	fp_elixir.visible = item_id == "elixir_vital"
	fp_fungo.visible = item_id == "fungo_curativo"
	fp_essencia.visible = item_id == "essencia_azul"
	tp_sword.visible = item_id == "wooden_sword"


func _free_later(node: Node, seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
	if is_instance_valid(node):
		node.queue_free()
