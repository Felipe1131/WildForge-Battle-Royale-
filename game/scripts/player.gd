extends CharacterBody3D

signal hp_changed(current_hp: int, max_hp: int)
signal player_died
signal status_message(text: String)
signal interact_prompt(text: String)
signal flash_effect(color: Color)

@export var walk_speed := 6.0
@export var sprint_speed := 9.0
@export var jump_velocity := 5.2
@export var mouse_sensitivity := 0.0025
@export var max_hp := 100

var hp := 100
var is_dead := false
var inventory_open := false
var attack_cooldown := 0.0
var hand_anim_time := 0.0
var is_swinging := false

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var attack_ray: RayCast3D = $Head/Camera3D/AttackRay
@onready var hand_pivot: Node3D = $Head/Camera3D/HandPivot

@onready var sword_model: Node3D = $Head/Camera3D/HandPivot/HeldItem/SwordModel
@onready var elixir_model: Node3D = $Head/Camera3D/HandPivot/HeldItem/ElixirModel
@onready var fungo_model: Node3D = $Head/Camera3D/HandPivot/HeldItem/FungoModel
@onready var essencia_model: Node3D = $Head/Camera3D/HandPivot/HeldItem/EssenciaModel

var base_hand_pos: Vector3
var base_hand_rot: Vector3


func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	base_hand_pos = hand_pivot.position
	base_hand_rot = hand_pivot.rotation
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	Inventory.inventory_changed.connect(_update_held_item_visual)
	Inventory.slot_selected.connect(_on_slot_selected)
	_update_held_item_visual()
	hp_changed.emit(hp, max_hp)


func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		if event is InputEventKey and event.pressed and event.keycode == KEY_R:
			Inventory.reset_starter_items()
			get_tree().reload_current_scene()
		return

	if event.is_action_pressed("toggle_inventory"):
		set_inventory_open(not inventory_open)
		return

	if inventory_open:
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))

	# Seleção da hotbar pelas teclas 1..9
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			Inventory.select_slot(event.keycode - KEY_1)

	# Seleção da hotbar pelo scroll do mouse
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			var prev := (Inventory.selected_slot - 1 + Inventory.HOTBAR_SIZE) % Inventory.HOTBAR_SIZE
			Inventory.select_slot(prev)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var next := (Inventory.selected_slot + 1) % Inventory.HOTBAR_SIZE
			Inventory.select_slot(next)

	if event.is_action_pressed("attack"):
		_handle_left_click()
	elif event.is_action_pressed("use_item"):
		_handle_right_click()
	elif event.is_action_pressed("interact"):
		_try_collect_looking_at()


func set_inventory_open(open: bool) -> void:
	inventory_open = open
	if inventory_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	if attack_cooldown > 0.0:
		attack_cooldown -= delta

	_update_hand_animation(delta)

	if is_dead:
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if inventory_open:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed)
		move_and_slide()
		interact_prompt.emit("")
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var current_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed

	if direction != Vector3.ZERO:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_speed)
		velocity.z = move_toward(velocity.z, 0.0, current_speed)

	move_and_slide()
	_check_interact_prompt()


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


func _handle_left_click() -> void:
	# Se estiver mirando em um coletável de perto, coleta ele também
	if _try_collect_looking_at():
		_trigger_swing()
		return

	if attack_cooldown > 0.0:
		return

	attack_cooldown = 0.4
	_trigger_swing()

	var selected := Inventory.get_selected_item()
	var damage := 5
	if not selected.is_empty():
		var info := Inventory.get_item_info(selected["id"])
		if info.get("type", "") == "weapon":
			damage = int(info.get("damage", 20))

	if attack_ray.is_colliding():
		var target := attack_ray.get_collider()
		if target and target.is_in_group("damageable") and target.has_method("take_damage"):
			target.take_damage(damage, global_position)


func _handle_right_click() -> void:
	var selected := Inventory.get_selected_item()
	if selected.is_empty():
		return

	var item_id: String = selected["id"]
	if item_id == "elixir_vital":
		if hp >= max_hp:
			status_message.emit("Sua vida já está cheia (100/100 HP)!")
			return

		var info := Inventory.get_item_info(item_id)
		var heal_amount := int(info.get("heal", 15))
		hp = mini(hp + heal_amount, max_hp)
		Inventory.consume_selected_item()
		hp_changed.emit(hp, max_hp)
		flash_effect.emit(Color(0.15, 0.95, 0.45, 0.28))
		status_message.emit("+%d HP recuperado com Elixir Vital!" % heal_amount)
		_trigger_swing()


func take_damage(amount: int) -> void:
	if is_dead:
		return

	hp = maxi(hp - amount, 0)
	hp_changed.emit(hp, max_hp)
	flash_effect.emit(Color(0.95, 0.1, 0.1, 0.35))
	status_message.emit("Você recebeu %d de dano! (%d/%d HP)" % [amount, hp, max_hp])

	if hp <= 0:
		is_dead = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		player_died.emit()


func _trigger_swing() -> void:
	is_swinging = true
	hand_anim_time = 0.0


func _update_hand_animation(delta: float) -> void:
	if is_swinging:
		hand_anim_time += delta * 10.0
		var swing := sin(hand_anim_time)
		hand_pivot.rotation = base_hand_rot + Vector3(-swing * 0.85, swing * 0.3, 0.0)
		hand_pivot.position = base_hand_pos + Vector3(0.0, -swing * 0.05, -swing * 0.12)
		if hand_anim_time >= PI:
			is_swinging = false
			hand_pivot.rotation = base_hand_rot
			hand_pivot.position = base_hand_pos
	else:
		# Balanço leve ao andar
		var horiz_speed := Vector2(velocity.x, velocity.z).length()
		if horiz_speed > 0.5 and is_on_floor():
			var t := Time.get_ticks_msec() * 0.008
			hand_pivot.position = base_hand_pos + Vector3(cos(t) * 0.015, abs(sin(t)) * 0.02, 0.0)
		else:
			hand_pivot.position = hand_pivot.position.lerp(base_hand_pos, delta * 10.0)
			hand_pivot.rotation = hand_pivot.rotation.lerp(base_hand_rot, delta * 10.0)


func _on_slot_selected(_index: int) -> void:
	_update_held_item_visual()


func _update_held_item_visual() -> void:
	if not is_inside_tree():
		return

	sword_model.visible = false
	elixir_model.visible = false
	fungo_model.visible = false
	essencia_model.visible = false

	var selected := Inventory.get_selected_item()
	if selected.is_empty():
		return

	match selected["id"]:
		"wooden_sword":
			sword_model.visible = true
		"elixir_vital":
			elixir_model.visible = true
		"fungo_curativo":
			fungo_model.visible = true
		"essencia_azul":
			essencia_model.visible = true
