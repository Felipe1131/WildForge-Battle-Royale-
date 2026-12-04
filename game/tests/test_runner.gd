extends Node

# Testes de integração reais do protótipo. Roda com:
# Godot_v4.7.2-stable_win64_console.exe --headless --path game res://tests/test_runner.tscn

class Dummy extends StaticBody3D:
	var hp := 100

	func _ready() -> void:
		add_to_group("damageable")

	func take_damage(amount: int, _from: Vector3) -> void:
		hp -= amount


var failures: Array[String] = []
var checks := 0

var main: Node3D
var player: Node
var hud: Node
var world: Node
var archer: Node


func _ready() -> void:
	Sfx.enabled = false
	await get_tree().process_frame

	var packed := load("res://scenes/main.tscn") as PackedScene
	main = packed.instantiate() as Node3D
	add_child(main)
	await _physics_frames(4)

	player = main.get_node("Player")
	hud = main.get_node("HUD")
	world = main.get_node("BlockWorld")
	archer = main.get_node("ArcherNPC")
	archer.process_mode = Node.PROCESS_MODE_DISABLED

	await _test_input_map()
	await _test_inventory_and_craft()
	await _test_hud_inventory_toggle()
	await _test_hud_craft_take()
	await _test_right_click_existing_stack()
	await _test_player_mining()
	await _test_tree_logs_and_leaves()
	await _test_protected_block()
	await _test_range_and_full_inventory()
	await _test_camera_toggle_and_collision()
	await _test_dash_and_collision()
	await _test_attack_combo_and_sword()

	await _finish()


# ------------------------------------------------------------------ testes

func _test_input_map() -> void:
	print("\n[0] Mapeamento de teclas")
	_check(_action_has_key("dash", KEY_SHIFT), "Shift está mapeado para o dash")
	_check(_action_has_key("toggle_camera", KEY_F3), "F3 está mapeado para a câmera")
	_check(_action_has_key("toggle_inventory", KEY_E), "E está mapeado para o inventário")
	_check(InputMap.action_get_events("toggle_inventory").size() == 1, "E é o único atalho do inventário")


func _test_inventory_and_craft() -> void:
	print("\n[1] Inventário e receita da mesa")
	Inventory.reset_starter_items()
	_check(Inventory.get_item_count("wooden_sword") == 1, "inventário inicial tem a espada")
	_check(Inventory.add_item("madeira", 4), "aceita 4 madeiras")
	_check(Inventory.get_item_count("madeira") == 4, "conta 4 madeiras")

	var wood_slot := _find_slot("madeira")
	var wood_stack := Inventory.take_from_slot(wood_slot)
	for i in range(4):
		Inventory.set_craft_slot(i, {"id": "madeira", "amount": 1})
	if int(wood_stack.get("amount", 0)) > 4:
		Inventory.add_item("madeira", int(wood_stack["amount"]) - 4)
	_check(Inventory.get_item_count("madeira") == 0, "as 4 madeiras saíram do inventário para a grade")

	var result := Inventory.get_craft_result()
	_check(str(result.get("id", "")) == "mesa_trabalho", "grade 2x2 completa reconhece a mesa")
	_check(int(result.get("amount", 0)) == 1, "receita rende 1 mesa")

	var crafted := Inventory.craft_from_grid()
	_check(str(crafted.get("id", "")) == "mesa_trabalho", "craft_from_grid fabrica a mesa")
	_check(Inventory.get_item_count("madeira") == 0, "consome as 4 madeiras")
	_check(Inventory.get_item_count("mesa_trabalho") == 1, "mesa entra no inventário")
	_check(Inventory.get_craft_result().is_empty(), "grade fica vazia após o craft")

	Inventory.clear_craft_grid()
	_check(Inventory.craft_from_grid().is_empty(), "não fabrica sem materiais")

	Inventory.reset_starter_items()


func _test_hud_inventory_toggle() -> void:
	print("\n[2] Abrir/fechar inventário com E")
	_check(not hud.inventory_overlay.visible, "inventário começa fechado")

	_send_action(hud, "toggle_inventory")
	_check(hud.inventory_overlay.visible, "E abre o inventário")
	_check(bool(player.inventory_open), "jogador entra em modo inventário")

	var echo := InputEventKey.new()
	echo.physical_keycode = KEY_E
	echo.keycode = KEY_E
	echo.pressed = true
	echo.echo = true
	hud._unhandled_input(echo)
	_check(hud.inventory_overlay.visible, "tecla segurada (echo) não reabre/fecha")

	_send_action(hud, "toggle_inventory")
	_check(not hud.inventory_overlay.visible, "E fecha o inventário")
	_check(not bool(player.inventory_open), "jogador volta ao controle normal")


func _test_hud_craft_take() -> void:
	print("\n[3] Dividir pilha e retirar o resultado pela interface")
	Inventory.reset_starter_items()
	Inventory.add_item("madeira", 4)
	hud.held_stack = Inventory.take_from_slot(_find_slot("madeira"))
	_check(int(hud.held_stack.get("amount", 0)) == 4, "mão do cursor pega a pilha de madeira")

	for i in range(4):
		hud._handle_right_click("craft", i)
	_check(hud.held_stack.is_empty(), "clique direito distribui 1 madeira por quadrado")

	var grid := Inventory.get_craft_grid()
	var grid_ok := true
	for i in range(4):
		if grid[i].is_empty() or str(grid[i]["id"]) != "madeira" or int(grid[i]["amount"]) != 1:
			grid_ok = false
	_check(grid_ok, "grade 2x2 fica com 1 madeira em cada quadrado")

	hud._refresh_all_slots()
	_check(hud._result_icon.visible, "resultado mostra ícone quando a receita é válida")

	hud._take_result()
	_check(Inventory.get_item_count("mesa_trabalho") == 1, "clique no resultado entrega a mesa")
	_check(Inventory.get_item_count("madeira") == 0, "clique no resultado consome a madeira")
	Inventory.reset_starter_items()


func _test_right_click_existing_stack() -> void:
	print("\n[3b] Clique direito sobre pilha existente não duplica itens")
	Inventory.reset_starter_items()
	Inventory.clear_craft_grid()

	# Um quadrado já tem 1 madeira; a mão do cursor segura outras 3.
	Inventory.set_craft_slot(0, {"id": "madeira", "amount": 1})
	hud.held_stack = {"id": "madeira", "amount": 3}
	hud._handle_right_click("craft", 0)

	var slot: Dictionary = Inventory.get_craft_grid()[0]
	_check(int(slot.get("amount", 0)) == 2, "colocar 1 sobre pilha soma apenas 1")
	_check(int(hud.held_stack.get("amount", 0)) == 2, "mão do cursor perde apenas 1 item")

	# A soma nunca pode passar do limite da pilha.
	Inventory.set_craft_slot(0, {"id": "madeira", "amount": 64})
	hud.held_stack = {"id": "madeira", "amount": 5}
	hud._handle_right_click("craft", 0)
	slot = Inventory.get_craft_grid()[0]
	_check(int(slot.get("amount", 0)) == 64, "pilha cheia permanece em 64")
	_check(int(hud.held_stack.get("amount", 0)) == 5, "item não é consumido quando a pilha está cheia")

	Inventory.clear_craft_grid()
	hud.held_stack = {}
	Inventory.reset_starter_items()


func _test_player_mining() -> void:
	print("\n[4] Mineração com as mãos pelo jogador")
	player.global_position = Vector3(0.0, 2.0, 0.0)
	player.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	player.head.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	player.attack_state = 0
	player.dash_time = 0.0
	await _physics_frames(4)

	var before := Inventory.get_item_count("terra")
	var target := Vector3i(0, -1, 0)
	_check(bool(world.has_cell(target)), "bloco de grama existe sob o jogador")

	Input.action_press("attack")
	await _physics_frames(130)
	Input.action_release("attack")
	await _physics_frames(2)

	_check(Inventory.get_item_count("terra") > before, "mineração entrega terra ao inventário")
	_check(not bool(world.has_cell(target)), "bloco minerado some do mundo")
	_check(player.attack_state == 0, "mineração não inicia golpe de espada")


func _test_tree_logs_and_leaves() -> void:
	print("\n[5] Troncos e folhas da árvore")
	var tree: Dictionary = world._trees[0]
	var logs: Array = tree["logs"].duplicate()
	var leaves: Array = tree["leaves"].duplicate()
	_check(logs.size() > 0, "árvore tem troncos")
	_check(leaves.size() > 0, "árvore tem folhas")

	var before := Inventory.get_item_count("madeira")
	for cell: Vector3i in logs:
		var result: Dictionary = world.mine_cell(cell, 10.0)
		_check(result.has("broken"), "tronco quebra com dano suficiente")
	_check(Inventory.get_item_count("madeira") == before + logs.size(), "cada tronco entrega 1 madeira")

	await get_tree().create_timer(1.35).timeout
	var remaining := 0
	for cell: Vector3i in leaves:
		if bool(world.has_cell(cell)):
			remaining += 1
	_check(remaining == 0, "folhas somem depois que os troncos acabam")


func _test_protected_block() -> void:
	print("\n[6] Proteção de blocos sob estruturas")
	var cell := Vector3i(4, -1, 4)
	_check(bool(world.has_cell(cell)), "bloco de teste existe")

	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 0.6, 1.0)
	shape.shape = box
	area.add_child(shape)
	area.position = Vector3(4.5, 0.35, 4.5)
	add_child(area)
	area.add_to_group("protected_above")
	await _physics_frames(3)

	_check(bool(world.is_protected(cell)), "estrutura acima marca o bloco como protegido")
	var result: Dictionary = world.mine_cell(cell, 10.0)
	_check(bool(result.get("protected", false)), "mine_cell recusa bloco protegido")
	_check(bool(world.has_cell(cell)), "bloco protegido continua no mundo")

	area.queue_free()
	await _physics_frames(2)


func _test_range_and_full_inventory() -> void:
	print("\n[7] Alcance da mineração e inventário cheio")
	var far_cell := Vector3i(0, 0, -6)
	world._add_cell(far_cell, "stone")
	player.global_position = Vector3(0.0, 1.0, 0.0)
	player.rotation = Vector3.ZERO
	player.head.rotation = Vector3(-0.6, 0.0, 0.0)
	player.attack_state = 0
	await _physics_frames(3)
	_check(not bool(player._aiming_at_block()), "não mira bloco fora do alcance")

	player.global_position = Vector3(0.0, 1.0, -3.0)
	await _physics_frames(3)
	_check(bool(player._aiming_at_block()), "mira bloco dentro do alcance")

	for i in range(Inventory.TOTAL_SLOTS):
		Inventory.slots[i] = {"id": "pedra", "amount": 64}
	Inventory.inventory_changed.emit()
	var ground := Vector3i(2, -1, 2)
	_check(bool(world.has_cell(ground)), "bloco de teste do inventário cheio existe")
	var result: Dictionary = world.mine_cell(ground, 10.0)
	_check(bool(result.get("full", false)), "bloco não quebra com inventário cheio")
	_check(bool(world.has_cell(ground)), "bloco permanece quando o drop não cabe")

	Inventory.reset_starter_items()
	player.head.rotation = Vector3.ZERO


func _test_camera_toggle_and_collision() -> void:
	print("\n[8] Câmera F3 e colisão")
	player.global_position = Vector3(0.0, 1.0, 0.0)
	player.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	player.head.rotation = Vector3.ZERO
	await _physics_frames(3)

	_send_key(player, KEY_F3)
	_check(bool(player.third_person), "F3 ativa a terceira pessoa")
	_check(player.tp_camera.current, "câmera de terceira pessoa fica ativa")
	_check(player.body_root.visible, "corpo do personagem fica visível")
	_check(not player.fp_rig.visible, "braço de primeira pessoa some")

	var wall := _make_box(Vector3(0.0, 1.5, 1.6), Vector3(4.0, 3.0, 0.3))
	await _physics_frames(30)
	_check(float(player.cam_distance) < 2.0, "câmera encurta ao encostar em parede")

	wall.queue_free()
	await _physics_frames(3)
	_send_key(player, KEY_F3)
	_check(not bool(player.third_person), "F3 volta para a primeira pessoa")
	_check(player.camera.current, "câmera de primeira pessoa volta a ficar ativa")
	_check(not player.body_root.visible, "corpo some em primeira pessoa")


func _test_dash_and_collision() -> void:
	print("\n[9] Dash com Shift e colisão")
	player.global_position = Vector3(0.0, 0.1, 0.0)
	player.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	player.dash_time = 0.0
	player.dash_cd = 0.0
	await _physics_frames(4)

	Input.action_press("dash")
	await _physics_frames(2)
	Input.action_release("dash")
	_check(player.dash_cd > 0.0, "ação de dash dispara pelo input")
	player.dash_time = 0.0
	player.dash_cd = 0.0
	player.velocity = Vector3.ZERO
	player.global_position = Vector3(0.0, 0.1, 0.0)
	player.dash_particles.emitting = false
	await _physics_frames(4)

	var wall := _make_box(Vector3(0.0, 1.5, -2.0), Vector3(6.0, 3.0, 0.4))
	await _physics_frames(2)

	var start_z: float = player.global_position.z
	player._start_dash()
	_check(player.dash_time > 0.0, "dash começa")
	_check(absf(player.dash_cd - 1.8) < 0.001, "dash define recarga de 1.8 s")
	_check(player.dash_dir.z < -0.5, "dash segue a direção da câmera/personagem")

	await _physics_frames(30)
	_check(player.dash_time <= 0.0, "dash termina")
	_check(player.global_position.z < start_z - 0.3, "dash avança para frente")
	_check(player.global_position.z > -1.8, "dash não atravessa a parede")
	_check(player.dash_cd > 0.0, "recarga continua ativa após o dash")

	Input.action_press("dash")
	await _physics_frames(2)
	Input.action_release("dash")
	_check(player.dash_time <= 0.0, "recarga impede dash infinito")

	player.rotation.y = PI / 2.0
	player.dash_cd = 0.0
	player.dash_time = 0.0
	player._start_dash()
	_check(player.dash_dir.x < -0.5, "dash usa a direção em que o personagem olha")
	player.dash_time = 0.0
	player.rotation.y = 0.0

	wall.queue_free()
	await _physics_frames(2)


func _test_attack_combo_and_sword() -> void:
	print("\n[10] Combo de 3 golpes e espada presa à mão")
	player.global_position = Vector3(0.0, 0.1, 0.0)
	player.rotation = Vector3.ZERO
	player.head.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	player.attack_state = 0
	player.attack_queued = false
	player.dash_time = 0.0
	await _physics_frames(3)

	if not bool(player.third_person):
		player._toggle_camera()
	await _physics_frames(2)

	var dummy := Dummy.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 1.8, 0.6)
	shape.shape = box
	dummy.add_child(shape)
	dummy.position = Vector3(0.0, 0.9, -1.6)
	add_child(dummy)
	await _physics_frames(3)

	var hp_before := dummy.hp
	player._try_start_attack()
	_check(player.attack_state == 1, "primeiro clique inicia preparação")
	_check(player.attack_index == 0, "primeiro golpe é o lateral")

	_advance_attack(0.12)
	_check(player.attack_state == 2, "golpe entra na fase ativa")
	_check(dummy.hp < hp_before, "golpe acerta o inimigo e causa dano")
	_check(player.shake_strength > 0.0, "impacto gera shake de câmera")
	_check(player.swing_arc.visible, "golpe mostra rastro visual")

	_advance_attack(0.12)
	_check(player.attack_state == 3, "golpe entra em recuperação")
	player._try_start_attack()
	_check(player.attack_queued, "segundo clique entra na fila do combo")
	_advance_attack(0.22)
	_check(player.attack_index == 1, "segundo golpe é o corte oposto")

	_advance_attack(0.12)
	_advance_attack(0.12)
	player._try_start_attack()
	_advance_attack(0.22)
	_check(player.attack_index == 2, "terceiro golpe é o de cima para baixo")

	_advance_attack(0.18)
	_advance_attack(0.14)
	_advance_attack(0.34)
	_check(player.attack_state == 0, "combo termina e volta ao estado normal")
	_check(dummy.hp < hp_before, "combo causou dano real")

	var sword_parent: Node = player.tp_sword.get_parent()
	_check(sword_parent != null and sword_parent.name == "SwordHolder", "espada presa ao holder da mão direita")
	var hand: Node3D = player.get_node("Body/RightArmPivot/RightHand")
	var dist: float = player.tp_sword.global_position.distance_to(hand.global_position)
	_check(dist < 1.2, "espada permanece junto da mão")

	player.attack_state = 2
	player.attack_index = 0
	player.attack_timer = 0.04
	var before_pos: Vector3 = player.tp_sword.global_position
	player._update_body_animation(0.2)
	var after_pos: Vector3 = player.tp_sword.global_position
	_check(before_pos.distance_to(after_pos) > 0.001, "espada acompanha a animação do braço")

	dummy.queue_free()
	await _physics_frames(2)


# ------------------------------------------------------------------ utilidades

func _action_has_key(action: String, keycode: int) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			if event.physical_keycode == keycode or event.keycode == keycode:
				return true
	return false


func _find_slot(item_id: String) -> int:
	for i in range(Inventory.TOTAL_SLOTS):
		var slot: Dictionary = Inventory.get_slot(i)
		if not slot.is_empty() and str(slot["id"]) == item_id:
			return i
	return -1


func _advance_attack(seconds: float) -> void:
	var elapsed := 0.0
	while elapsed < seconds:
		player._advance_attack(0.01)
		elapsed += 0.01


func _physics_frames(count: int) -> void:
	for i in range(count):
		await get_tree().physics_frame


func _send_action(node: Node, action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	node._unhandled_input(event)


func _send_key(node: Node, keycode: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = true
	node._unhandled_input(event)


func _make_box(position: Vector3, size: Vector3, group_name: String = "") -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = position
	add_child(body)
	if group_name != "":
		body.add_to_group(group_name)
	return body


func _check(condition: bool, label: String) -> void:
	checks += 1
	if condition:
		print("  OK   ", label)
	else:
		failures.append(label)
		printerr("  FAIL ", label)


func _finish() -> void:
	print("\n----------------------------------------")
	print("Testes: %d | Falhas: %d" % [checks, failures.size()])

	# Deixa os sons/partículas terminarem e libera os recursos antes de sair,
	# para o console não terminar com avisos de instâncias pendentes.
	await get_tree().create_timer(0.7).timeout
	for audio in get_tree().root.find_children("*", "AudioStreamPlayer", true, false):
		audio.stop()
		audio.stream = null
	for audio in get_tree().root.find_children("*", "AudioStreamPlayer3D", true, false):
		audio.stop()
		audio.stream = null
	Sfx.clear_cache()
	for child in get_children():
		child.queue_free()
	await get_tree().process_frame

	if failures.is_empty():
		print("RESULTADO: TODOS OS TESTES PASSARAM")
		get_tree().quit(0)
	else:
		for failure in failures:
			printerr("FALHOU: " + failure)
		print("RESULTADO: FALHOU")
		get_tree().quit(1)
