extends Node

# Captura telas reais do jogo para validação visual. Roda em janela:
# Godot_v4.7.2-stable_win64_console.exe --path game --fixed-fps 60 res://tests/visual_capture.tscn

var main: Node3D
var player: Node
var hud: Node


func _ready() -> void:
	await get_tree().process_frame
	var out_dir := ProjectSettings.globalize_path("res://tests/out")
	DirAccess.make_dir_recursive_absolute(out_dir)

	main = (load("res://scenes/main.tscn") as PackedScene).instantiate() as Node3D
	add_child(main)
	await _frames(20)

	player = main.get_node("Player")
	hud = main.get_node("HUD")
	var archer: Node = main.get_node("ArcherNPC")
	archer.process_mode = Node.PROCESS_MODE_DISABLED

	# Vista do personagem perto de uma árvore.
	player.global_position = Vector3(-3.5, 0.3, 5.5)
	player.rotation = Vector3(0.0, 0.62, 0.0)
	player.head.rotation = Vector3(-0.12, 0.0, 0.0)
	player.velocity = Vector3.ZERO
	_send_key(player, KEY_F3)
	await _frames(40)
	await _capture("01_third_person.png")

	# Pose de golpe lateral com rastro.
	player._begin_attack(0)
	player.attack_state = 2
	player.attack_timer = 0.06
	player.attack_hit_done = true
	player.set_physics_process(false)
	player._update_body_animation(1.0)
	player.swing_arc.flash(Color(1.0, 0.82, 0.28), 1.2)
	await _frames(3)
	await _capture("02_attack.png")
	player.set_physics_process(true)
	player.attack_state = 0

	# Primeira pessoa minerando: rachaduras no bloco.
	_send_key(player, KEY_F3)
	player.global_position = Vector3(0.0, 2.0, 0.0)
	player.rotation = Vector3.ZERO
	player.head.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	player.velocity = Vector3.ZERO
	await _frames(6)
	Input.action_press("attack")
	await _frames(28)
	await _capture("03_mining_crack.png")
	Input.action_release("attack")
	await _frames(4)

	# Inventário com a receita da mesa montada.
	player.head.rotation = Vector3.ZERO
	Inventory.add_item("madeira", 4)
	for i in range(4):
		Inventory.set_craft_slot(i, {"id": "madeira", "amount": 1})
	hud._refresh_all_slots()
	hud._toggle_inventory()
	await _frames(8)
	await _capture("04_inventory.png")

	print("Capturas salvas em ", out_dir)
	get_tree().quit(0)


func _frames(count: int) -> void:
	for i in range(count):
		await get_tree().process_frame


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := "res://tests/out/" + file_name
	var error := image.save_png(path)
	print("captura ", path, " -> ", error)


func _send_key(node: Node, keycode: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = true
	node._unhandled_input(event)
