extends CanvasLayer

@export var player_path: NodePath

var player: Node = null
var hotbar_slot_panels: Array[PanelContainer] = []
var inv_slot_panels: Array[PanelContainer] = []
var selected_swap_index: int = -1
var status_timer: float = 0.0
var flash_alpha: float = 0.0
var flash_color: Color = Color(1, 0, 0, 0)

@onready var hp_bar: ProgressBar = $BottomUI/VBoxContainer/HealthBarContainer/HealthBar
@onready var hp_label: Label = $BottomUI/VBoxContainer/HealthBarContainer/HealthLabel
@onready var selected_item_label: Label = $BottomUI/VBoxContainer/SelectedItemLabel
@onready var hotbar_container: HBoxContainer = $BottomUI/VBoxContainer/HotbarContainer
@onready var interact_label: Label = $CenterUI/InteractLabel
@onready var status_label: Label = $CenterUI/StatusLabel
@onready var flash_rect: ColorRect = $FlashRect

@onready var inventory_overlay: Control = $InventoryOverlay
@onready var backpack_grid: GridContainer = $InventoryOverlay/Panel/Margin/HBox/LeftCol/BackpackGrid
@onready var inv_hotbar_grid: GridContainer = $InventoryOverlay/Panel/Margin/HBox/LeftCol/InvHotbarGrid
@onready var fungo_count_label: Label = $InventoryOverlay/Panel/Margin/HBox/RightCol/IngredientsBox/FungoCountLabel
@onready var essencia_count_label: Label = $InventoryOverlay/Panel/Margin/HBox/RightCol/IngredientsBox/EssenciaCountLabel
@onready var craft_button: Button = $InventoryOverlay/Panel/Margin/HBox/RightCol/CraftButton
@onready var craft_feedback_label: Label = $InventoryOverlay/Panel/Margin/HBox/RightCol/CraftFeedbackLabel

@onready var death_overlay: Control = $DeathOverlay
@onready var restart_button: Button = $DeathOverlay/VBox/RestartButton


func _ready() -> void:
	_build_hotbar_ui()
	_build_inventory_ui()

	inventory_overlay.visible = false
	death_overlay.visible = false
	interact_label.text = ""
	status_label.text = ""

	Inventory.inventory_changed.connect(_refresh_all_slots)
	Inventory.slot_selected.connect(_on_slot_selected)
	Inventory.item_crafted.connect(_on_item_crafted)
	craft_button.pressed.connect(_on_craft_pressed)
	restart_button.pressed.connect(_on_restart_pressed)

	if player_path != NodePath():
		player = get_node_or_null(player_path)
	if player == null:
		player = get_tree().get_first_node_in_group("player")

	if player:
		player.hp_changed.connect(_on_hp_changed)
		player.player_died.connect(_on_player_died)
		player.status_message.connect(_on_status_message)
		player.interact_prompt.connect(_on_interact_prompt)
		player.flash_effect.connect(_on_flash_effect)
		_on_hp_changed(player.hp, player.max_hp)

	_refresh_all_slots()


func _process(delta: float) -> void:
	if status_timer > 0.0:
		status_timer -= delta
		if status_timer <= 0.0:
			status_label.text = ""

	if flash_alpha > 0.0:
		flash_alpha = maxf(flash_alpha - delta * 1.8, 0.0)
		flash_rect.color = Color(flash_color.r, flash_color.g, flash_color.b, flash_alpha)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		if player and not player.is_dead:
			_toggle_inventory()


func _toggle_inventory() -> void:
	inventory_overlay.visible = not inventory_overlay.visible
	selected_swap_index = -1
	if player and player.has_method("set_inventory_open"):
		player.set_inventory_open(inventory_overlay.visible)
	_refresh_all_slots()


func _build_hotbar_ui() -> void:
	for child in hotbar_container.get_children():
		child.queue_free()
	hotbar_slot_panels.clear()

	for i in range(Inventory.HOTBAR_SIZE):
		var slot := _create_slot_panel(i, true)
		hotbar_container.add_child(slot)
		hotbar_slot_panels.append(slot)


func _build_inventory_ui() -> void:
	for child in backpack_grid.get_children():
		child.queue_free()
	for child in inv_hotbar_grid.get_children():
		child.queue_free()
	inv_slot_panels.clear()
	inv_slot_panels.resize(Inventory.TOTAL_SLOTS)

	# Mochila: índices 9..26
	for i in range(Inventory.HOTBAR_SIZE, Inventory.TOTAL_SLOTS):
		var slot := _create_slot_panel(i, false)
		backpack_grid.add_child(slot)
		inv_slot_panels[i] = slot

	# Hotbar dentro do inventário: índices 0..8
	for i in range(Inventory.HOTBAR_SIZE):
		var slot := _create_slot_panel(i, true)
		inv_hotbar_grid.add_child(slot)
		inv_slot_panels[i] = slot


func _create_slot_panel(slot_idx: int, show_number: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(64, 64)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	var icon := ColorRect.new()
	icon.name = "Icon"
	icon.custom_minimum_size = Vector2(26, 26)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(icon)

	var name_lbl := Label.new()
	name_lbl.name = "ItemName"
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_lbl)

	var overlay := Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(overlay)

	if show_number:
		var num_lbl := Label.new()
		num_lbl.name = "KeyNum"
		num_lbl.text = str(slot_idx + 1)
		num_lbl.position = Vector2(4, 1)
		num_lbl.add_theme_font_size_override("font_size", 10)
		num_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8, 0.85))
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(num_lbl)

	var count_lbl := Label.new()
	count_lbl.name = "Count"
	count_lbl.position = Vector2(36, 42)
	count_lbl.custom_minimum_size = Vector2(24, 18)
	count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_lbl.add_theme_font_size_override("font_size", 12)
	count_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(count_lbl)

	panel.gui_input.connect(_on_inventory_slot_clicked.bind(slot_idx))
	return panel


func _on_inventory_slot_clicked(event: InputEvent, slot_idx: int) -> void:
	if not inventory_overlay.visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_swap_index == -1:
			if not Inventory.get_slot(slot_idx).is_empty():
				selected_swap_index = slot_idx
		else:
			Inventory.swap_slots(selected_swap_index, slot_idx)
			selected_swap_index = -1
		_refresh_all_slots()


func _refresh_all_slots() -> void:
	for i in range(Inventory.HOTBAR_SIZE):
		var is_sel := (i == Inventory.selected_slot)
		_update_slot_visual(hotbar_slot_panels[i], Inventory.get_slot(i), is_sel, false)

	for i in range(Inventory.TOTAL_SLOTS):
		var is_swap := (i == selected_swap_index)
		_update_slot_visual(inv_slot_panels[i], Inventory.get_slot(i), false, is_swap)

	var current := Inventory.get_selected_item()
	if current.is_empty():
		selected_item_label.text = "Mão Vazia"
	else:
		var info := Inventory.get_item_info(current["id"])
		selected_item_label.text = "%s (x%d)" % [info.get("name", ""), current["amount"]]

	# Atualiza painel de crafting
	var fungos := Inventory.get_item_count("fungo_curativo")
	var essencias := Inventory.get_item_count("essencia_azul")
	fungo_count_label.text = "• Fungo Curativo: %d / 1" % fungos
	essencia_count_label.text = "• Essência Azul: %d / 1" % essencias
	fungo_count_label.add_theme_color_override("font_color", Color(0.4, 1, 0.4) if fungos >= 1 else Color(1, 0.45, 0.45))
	essencia_count_label.add_theme_color_override("font_color", Color(0.4, 1, 0.4) if essencias >= 1 else Color(1, 0.45, 0.45))
	craft_button.disabled = not Inventory.can_craft_elixir_vital()


func _update_slot_visual(panel: PanelContainer, slot_data: Dictionary, is_selected: bool, is_swap: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.14, 0.16, 0.88)
	style.set_border_width_all(3 if (is_selected or is_swap) else 2)
	if is_swap:
		style.border_color = Color(1.0, 0.85, 0.15, 1.0)
	elif is_selected:
		style.border_color = Color(1.0, 1.0, 1.0, 1.0)
	else:
		style.border_color = Color(0.38, 0.38, 0.42, 0.9)
	style.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", style)

	var icon: ColorRect = panel.find_child("Icon", true, false)
	var name_lbl: Label = panel.find_child("ItemName", true, false)
	var count_lbl: Label = panel.find_child("Count", true, false)

	if slot_data.is_empty():
		icon.visible = false
		name_lbl.text = ""
		count_lbl.text = ""
	else:
		var info := Inventory.get_item_info(slot_data["id"])
		icon.visible = true
		icon.color = info.get("color", Color.WHITE)
		name_lbl.text = info.get("short_name", "")
		var amt := int(slot_data["amount"])
		count_lbl.text = str(amt) if amt > 1 else ""


func _on_slot_selected(_index: int) -> void:
	_refresh_all_slots()


func _on_craft_pressed() -> void:
	if Inventory.craft_elixir_vital():
		craft_feedback_label.text = "Elixir Vital craftado com sucesso!"
	else:
		craft_feedback_label.text = "Faltam ingredientes ou espaço!"


func _on_item_crafted(_item_id: String) -> void:
	_refresh_all_slots()


func _on_hp_changed(current_hp: int, max_hp: int) -> void:
	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_label.text = "%d / %d HP" % [current_hp, max_hp]


func _on_interact_prompt(text: String) -> void:
	interact_label.text = text


func _on_status_message(text: String) -> void:
	status_label.text = text
	status_timer = 2.6


func _on_flash_effect(color: Color) -> void:
	flash_color = color
	flash_alpha = color.a


func _on_player_died() -> void:
	inventory_overlay.visible = false
	death_overlay.visible = true


func _on_restart_pressed() -> void:
	Inventory.reset_starter_items()
	get_tree().reload_current_scene()
