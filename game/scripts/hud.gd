extends CanvasLayer

@export var player_path: NodePath

var player: Node = null
var hotbar_panels: Array[PanelContainer] = []
var inv_panels: Array[PanelContainer] = []
var craft_panels: Array[PanelContainer] = []
var held_stack: Dictionary = {}

var status_timer := 0.0
var flash_alpha := 0.0
var flash_color := Color(1, 0, 0, 0)

var _style_normal: StyleBoxFlat
var _style_selected: StyleBoxFlat
var _style_swap: StyleBoxFlat
var _style_result: StyleBoxFlat
var _cursor_icon: TextureRect
var _cursor_count: Label
var _result_icon: TextureRect
var _result_count: Label

@onready var hp_bar: ProgressBar = $BottomUI/VBoxContainer/HealthBarContainer/HealthBar
@onready var hp_label: Label = $BottomUI/VBoxContainer/HealthBarContainer/HealthLabel
@onready var selected_item_label: Label = $BottomUI/VBoxContainer/SelectedItemLabel
@onready var hotbar_container: HBoxContainer = $BottomUI/VBoxContainer/HotbarContainer
@onready var interact_label: Label = $CenterUI/InteractLabel
@onready var status_label: Label = $CenterUI/StatusLabel
@onready var flash_rect: ColorRect = $FlashRect

@onready var inventory_overlay: Control = $InventoryOverlay
@onready var backpack_grid: GridContainer = $InventoryOverlay/Panel/Margin/VBox/HBox/LeftCol/BackpackGrid
@onready var inv_hotbar_grid: GridContainer = $InventoryOverlay/Panel/Margin/VBox/HBox/LeftCol/InvHotbarGrid
@onready var craft_grid: GridContainer = $InventoryOverlay/Panel/Margin/VBox/CraftSection/CraftBlock/CraftGrid
@onready var result_slot: PanelContainer = $InventoryOverlay/Panel/Margin/VBox/CraftSection/ResultSlot
@onready var recipe_list: VBoxContainer = $InventoryOverlay/Panel/Margin/VBox/HBox/RightCol/RecipeList
@onready var craft_feedback_label: Label = $InventoryOverlay/Panel/Margin/VBox/CraftSection/CraftHint/CraftFeedbackLabel
@onready var cursor_item: PanelContainer = $CursorItem

@onready var death_overlay: Control = $DeathOverlay
@onready var restart_button: Button = $DeathOverlay/VBox/RestartButton


func _ready() -> void:
	_build_styles()
	_build_hotbar_ui()
	_build_inventory_ui()
	_build_craft_ui()
	_build_cursor_ui()

	inventory_overlay.visible = false
	death_overlay.visible = false
	cursor_item.visible = false
	interact_label.text = ""
	status_label.text = ""

	Inventory.inventory_changed.connect(_refresh_all_slots)
	Inventory.slot_selected.connect(_on_slot_selected)
	Inventory.item_crafted.connect(_on_item_crafted)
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

	if inventory_overlay.visible and not held_stack.is_empty():
		cursor_item.visible = true
		var viewport_size := get_viewport().get_visible_rect().size
		var mouse := get_viewport().get_mouse_position()
		cursor_item.position = Vector2(
			clampf(mouse.x + 12.0, 0.0, viewport_size.x - 52.0),
			clampf(mouse.y + 12.0, 0.0, viewport_size.y - 52.0)
		)
	else:
		cursor_item.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		if player and not player.is_dead:
			_toggle_inventory()
			get_viewport().set_input_as_handled()
		return

	if inventory_overlay.visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_toggle_inventory()
		get_viewport().set_input_as_handled()


func _toggle_inventory() -> void:
	if inventory_overlay.visible:
		_close_inventory()
	else:
		inventory_overlay.visible = true
		craft_feedback_label.text = ""
		_refresh_all_slots()
		if player and player.has_method("set_inventory_open"):
			player.set_inventory_open(true)


func _close_inventory() -> void:
	if not held_stack.is_empty():
		if Inventory.can_add_item(str(held_stack["id"]), int(held_stack["amount"])):
			Inventory.add_item(str(held_stack["id"]), int(held_stack["amount"]))
			held_stack = {}
		else:
			craft_feedback_label.text = "Inventário cheio: não dá para guardar o item na mão."
			return

	if not Inventory.return_craft_grid():
		craft_feedback_label.text = "Sem espaço para devolver os itens da grade."
		return

	inventory_overlay.visible = false
	craft_feedback_label.text = ""
	held_stack = {}
	if player and player.has_method("set_inventory_open"):
		player.set_inventory_open(false)


func _build_styles() -> void:
	_style_normal = _make_style(Color(0.14, 0.14, 0.16, 0.95), Color(0.38, 0.38, 0.42, 0.9), 2)
	_style_selected = _make_style(Color(0.2, 0.2, 0.24, 0.98), Color(1.0, 1.0, 1.0, 1.0), 3)
	_style_swap = _make_style(Color(0.24, 0.2, 0.1, 0.98), Color(1.0, 0.85, 0.15, 1.0), 3)
	_style_result = _make_style(Color(0.16, 0.24, 0.16, 0.98), Color(0.5, 1.0, 0.5, 1.0), 3)


func _make_style(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(4)
	return style


func _build_hotbar_ui() -> void:
	for child in hotbar_container.get_children():
		child.queue_free()
	hotbar_panels.clear()
	for i in range(Inventory.HOTBAR_SIZE):
		var panel := _make_slot("hotbar", i, true)
		hotbar_container.add_child(panel)
		hotbar_panels.append(panel)


func _build_inventory_ui() -> void:
	for child in backpack_grid.get_children():
		child.queue_free()
	for child in inv_hotbar_grid.get_children():
		child.queue_free()
	inv_panels.clear()
	inv_panels.resize(Inventory.TOTAL_SLOTS)

	for i in range(Inventory.HOTBAR_SIZE, Inventory.TOTAL_SLOTS):
		var panel := _make_slot("inv", i, false)
		backpack_grid.add_child(panel)
		inv_panels[i] = panel

	for i in range(Inventory.HOTBAR_SIZE):
		var panel := _make_slot("hotbar", i, true)
		inv_hotbar_grid.add_child(panel)
		inv_panels[i] = panel


func _build_craft_ui() -> void:
	for child in craft_grid.get_children():
		child.queue_free()
	craft_panels.clear()
	for i in range(Inventory.CRAFT_SIZE):
		var panel := _make_slot("craft", i, false)
		craft_grid.add_child(panel)
		craft_panels.append(panel)

	_build_result_slot()
	_build_recipe_labels()


func _build_result_slot() -> void:
	for child in result_slot.get_children():
		child.queue_free()
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_slot.add_child(root)

	_result_icon = TextureRect.new()
	_result_icon.position = Vector2(14, 9)
	_result_icon.size = Vector2(34, 34)
	_result_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_result_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_result_icon)

	_result_count = Label.new()
	_result_count.position = Vector2(36, 40)
	_result_count.size = Vector2(22, 16)
	_result_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_result_count.add_theme_font_size_override("font_size", 12)
	_result_count.add_theme_color_override("font_outline_color", Color.BLACK)
	_result_count.add_theme_constant_override("outline_size", 2)
	_result_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_result_count)

	result_slot.gui_input.connect(_on_slot_gui.bind("result", 0))


func _build_recipe_labels() -> void:
	for child in recipe_list.get_children():
		child.queue_free()
	var label1 := Label.new()
	label1.name = "RecipeWorkbench"
	label1.add_theme_font_size_override("font_size", 13)
	label1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recipe_list.add_child(label1)

	var label2 := Label.new()
	label2.name = "RecipeElixir"
	label2.add_theme_font_size_override("font_size", 13)
	label2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recipe_list.add_child(label2)


func _build_cursor_ui() -> void:
	for child in cursor_item.get_children():
		child.queue_free()
	cursor_item.add_theme_stylebox_override("panel", _style_selected)

	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cursor_item.add_child(root)

	_cursor_icon = TextureRect.new()
	_cursor_icon.position = Vector2(8, 6)
	_cursor_icon.size = Vector2(32, 32)
	_cursor_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cursor_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cursor_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_cursor_icon)

	_cursor_count = Label.new()
	_cursor_count.position = Vector2(26, 32)
	_cursor_count.size = Vector2(22, 16)
	_cursor_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_cursor_count.add_theme_font_size_override("font_size", 12)
	_cursor_count.add_theme_color_override("font_outline_color", Color.BLACK)
	_cursor_count.add_theme_constant_override("outline_size", 2)
	_cursor_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_cursor_count)


func _make_slot(kind: String, index: int, show_key: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(56, 56)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _style_normal)

	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(root)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.position = Vector2(12, 8)
	icon.size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon)

	var count := Label.new()
	count.name = "Count"
	count.position = Vector2(30, 36)
	count.size = Vector2(22, 16)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.add_theme_font_size_override("font_size", 12)
	count.add_theme_color_override("font_color", Color.WHITE)
	count.add_theme_color_override("font_outline_color", Color.BLACK)
	count.add_theme_constant_override("outline_size", 2)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(count)

	if show_key:
		var number := Label.new()
		number.name = "KeyNum"
		number.text = str(index + 1)
		number.position = Vector2(4, 1)
		number.add_theme_font_size_override("font_size", 10)
		number.add_theme_color_override("font_color", Color(0.82, 0.82, 0.82, 0.9))
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(number)

	panel.set_meta("icon", icon)
	panel.set_meta("count", count)
	panel.gui_input.connect(_on_slot_gui.bind(kind, index))
	return panel


func _on_slot_gui(event: InputEvent, kind: String, index: int) -> void:
	if not inventory_overlay.visible:
		return
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index != MOUSE_BUTTON_LEFT and event.button_index != MOUSE_BUTTON_RIGHT:
		return

	if kind == "result":
		if event.button_index == MOUSE_BUTTON_LEFT:
			_take_result()
		return

	if event.button_index == MOUSE_BUTTON_RIGHT:
		_handle_right_click(kind, index)
	else:
		_handle_left_click(kind, index)
	_refresh_all_slots()


func _handle_left_click(kind: String, index: int) -> void:
	var slot := _get_slot_data(kind, index)
	if held_stack.is_empty():
		if slot.is_empty():
			return
		held_stack = _take_slot(kind, index)
	else:
		held_stack = _put_slot(kind, index, held_stack)


# Clique direito: com a mão vazia pega metade; com item na mão coloca 1.
# É o que permite dividir uma pilha de madeira entre os 4 quadrados do craft.
func _handle_right_click(kind: String, index: int) -> void:
	var slot := _get_slot_data(kind, index)
	if held_stack.is_empty():
		if slot.is_empty():
			return
		var whole := _take_slot(kind, index)
		var half := int(ceili(float(whole["amount"]) / 2.0))
		var keep := int(whole["amount"]) - half
		if keep > 0:
			_set_slot_data(kind, index, {"id": whole["id"], "amount": keep})
		held_stack = {"id": whole["id"], "amount": half}
		return

	if slot.is_empty():
		_set_slot_data(kind, index, {"id": held_stack["id"], "amount": 1})
	elif str(slot["id"]) == str(held_stack["id"]):
		var max_stack := int(Inventory.get_item_info(str(slot["id"])).get("max_stack", 64))
		if int(slot["amount"]) >= max_stack:
			return
		_set_slot_data(kind, index, {"id": slot["id"], "amount": int(slot["amount"]) + 1})
	else:
		return

	held_stack["amount"] = int(held_stack["amount"]) - 1
	if int(held_stack["amount"]) <= 0:
		held_stack = {}


func _set_slot_data(kind: String, index: int, stack: Dictionary) -> void:
	if kind == "craft":
		Inventory.set_craft_slot(index, stack)
	else:
		Inventory.set_slot(index, stack)


func _get_slot_data(kind: String, index: int) -> Dictionary:
	if kind == "craft":
		return Inventory.get_craft_grid()[index]
	return Inventory.get_slot(index)


func _take_slot(kind: String, index: int) -> Dictionary:
	if kind == "craft":
		return Inventory.take_craft_slot(index)
	return Inventory.take_from_slot(index)


func _put_slot(kind: String, index: int, stack: Dictionary) -> Dictionary:
	if kind == "craft":
		var current := Inventory.get_craft_grid()[index]
		if current.is_empty():
			Inventory.set_craft_slot(index, stack)
			return {}
		if current["id"] == stack["id"]:
			var max_stack := int(Inventory.get_item_info(str(stack["id"])).get("max_stack", 64))
			var space := max_stack - int(current["amount"])
			if space > 0:
				var move := mini(space, int(stack["amount"]))
				current["amount"] = int(current["amount"]) + move
				Inventory.set_craft_slot(index, current)
				var left := int(stack["amount"]) - move
				if left <= 0:
					return {}
				return {"id": stack["id"], "amount": left}
			return stack
		Inventory.set_craft_slot(index, stack)
		return current
	return Inventory.place_in_slot(index, stack)


func _take_result() -> void:
	var result := Inventory.craft_from_grid()
	if result.is_empty():
		craft_feedback_label.text = "Faltam materiais ou espaço no inventário."
		return
	var info := Inventory.get_item_info(str(result["id"]))
	craft_feedback_label.text = "Fabricado: %s" % info.get("name", result["id"])
	Sfx.play_ui(self, "craft")
	_refresh_all_slots()


func _refresh_all_slots() -> void:
	if hotbar_panels.size() < Inventory.HOTBAR_SIZE:
		return

	for i in range(Inventory.HOTBAR_SIZE):
		_paint_slot(hotbar_panels[i], Inventory.get_slot(i), i == Inventory.selected_slot, false)

	for i in range(Inventory.HOTBAR_SIZE, Inventory.TOTAL_SLOTS):
		if inv_panels[i] != null:
			_paint_slot(inv_panels[i], Inventory.get_slot(i), false, false)

	for i in range(Inventory.CRAFT_SIZE):
		if i < craft_panels.size():
			_paint_slot(craft_panels[i], Inventory.get_craft_grid()[i], false, false)

	_paint_result()
	_update_selected_label()
	_update_recipes()
	_update_cursor_preview()


func _paint_slot(panel: PanelContainer, slot: Dictionary, is_selected: bool, is_swap: bool) -> void:
	if panel == null:
		return
	panel.add_theme_stylebox_override("panel", _style_swap if is_swap else (_style_selected if is_selected else _style_normal))
	var icon: TextureRect = panel.get_meta("icon")
	var count: Label = panel.get_meta("count")

	if slot.is_empty():
		icon.texture = null
		icon.visible = false
		count.text = ""
		panel.tooltip_text = ""
	else:
		var info := Inventory.get_item_info(str(slot["id"]))
		icon.texture = Inventory.get_item_icon(str(slot["id"]))
		icon.visible = true
		var amount := int(slot["amount"])
		count.text = str(amount) if amount > 1 else ""
		panel.tooltip_text = str(info.get("name", ""))


func _paint_result() -> void:
	var result := Inventory.get_craft_result()
	result_slot.add_theme_stylebox_override("panel", _style_result if not result.is_empty() else _style_normal)
	if result.is_empty():
		_result_icon.texture = null
		_result_icon.visible = false
		_result_count.text = ""
		result_slot.tooltip_text = ""
	else:
		var info := Inventory.get_item_info(str(result["id"]))
		_result_icon.texture = Inventory.get_item_icon(str(result["id"]))
		_result_icon.visible = true
		_result_count.text = str(int(result["amount"])) if int(result["amount"]) > 1 else ""
		result_slot.tooltip_text = "Pegar %s" % info.get("name", result["id"])


func _update_cursor_preview() -> void:
	if held_stack.is_empty():
		cursor_item.visible = false
		return
	cursor_item.visible = inventory_overlay.visible
	_cursor_icon.texture = Inventory.get_item_icon(str(held_stack["id"]))
	var amount := int(held_stack["amount"])
	_cursor_count.text = str(amount) if amount > 1 else ""


func _update_selected_label() -> void:
	var current := Inventory.get_selected_item()
	if current.is_empty():
		selected_item_label.text = "Mão Vazia"
		return
	var info := Inventory.get_item_info(str(current["id"]))
	selected_item_label.text = "%s (x%d)" % [info.get("name", ""), int(current["amount"])]


func _update_recipes() -> void:
	var workbench := recipe_list.get_node_or_null("RecipeWorkbench") as Label
	var elixir := recipe_list.get_node_or_null("RecipeElixir") as Label
	if workbench == null or elixir == null:
		return

	var wood := Inventory.get_item_count("madeira")
	workbench.text = "Mesa de Trabalho — 4x Madeira nos 4 quadrados"
	workbench.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5) if wood >= 4 else Color(0.75, 0.75, 0.78))

	var has_fungo := Inventory.get_item_count("fungo_curativo") >= 1
	var has_essencia := Inventory.get_item_count("essencia_azul") >= 1
	elixir.text = "Elixir Vital — 1x Fungo + 1x Essência"
	elixir.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5) if (has_fungo and has_essencia) else Color(0.75, 0.75, 0.78))


func _on_slot_selected(_index: int) -> void:
	_refresh_all_slots()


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
	held_stack = {}
	death_overlay.visible = true


func _on_restart_pressed() -> void:
	Inventory.reset_starter_items()
	get_tree().reload_current_scene()
