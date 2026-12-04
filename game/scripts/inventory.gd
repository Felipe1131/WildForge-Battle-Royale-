extends Node

signal inventory_changed
signal slot_selected(index: int)
signal item_crafted(item_id: String)

const HOTBAR_SIZE := 9
const TOTAL_SLOTS := 27
const CRAFT_SIZE := 4

const ITEM_DB := {
	"wooden_sword": {
		"name": "Espada de Madeira",
		"short_name": "Espada",
		"type": "weapon",
		"damage": 20,
		"max_stack": 1,
		"color": Color(0.72, 0.5, 0.25),
		"description": "Espada inicial de madeira. Causa 20 de dano."
	},
	"elixir_vital": {
		"name": "Elixir Vital",
		"short_name": "Elixir",
		"type": "consumable",
		"heal": 15,
		"max_stack": 16,
		"color": Color(0.15, 0.9, 0.95),
		"description": "Clique direito para recuperar 15 HP."
	},
	"fungo_curativo": {
		"name": "Fungo Curativo",
		"short_name": "Fungo",
		"type": "ingredient",
		"max_stack": 64,
		"color": Color(0.92, 0.28, 0.22),
		"description": "Cogumelo medicinal. Usado para craftar Elixir Vital."
	},
	"essencia_azul": {
		"name": "Essência Azul",
		"short_name": "Essência",
		"type": "ingredient",
		"max_stack": 64,
		"color": Color(0.25, 0.65, 1.0),
		"description": "Flor azul fluorescente. Usada para craftar Elixir Vital."
	},
	"madeira": {
		"name": "Bloco de Madeira",
		"short_name": "Madeira",
		"type": "material",
		"max_stack": 64,
		"color": Color(0.55, 0.36, 0.18),
		"description": "Tronco coletado das árvores. Base do crafting."
	},
	"terra": {
		"name": "Bloco de Terra",
		"short_name": "Terra",
		"type": "material",
		"max_stack": 64,
		"color": Color(0.42, 0.3, 0.16),
		"description": "Terra do chão. Pode virar construção no futuro."
	},
	"pedra": {
		"name": "Bloco de Pedra",
		"short_name": "Pedra",
		"type": "material",
		"max_stack": 64,
		"color": Color(0.52, 0.54, 0.58),
		"description": "Pedra bruta quebrada com as mãos."
	},
	"mesa_trabalho": {
		"name": "Mesa de Trabalho",
		"short_name": "Mesa",
		"type": "block",
		"max_stack": 16,
		"color": Color(0.62, 0.42, 0.2),
		"description": "Feita com 4 madeiras. Base para receitas avançadas."
	}
}

# Receitas: "pattern" é moldada (grade 2x2, "" = vazio); "shapeless" conta itens.
const RECIPES := [
	{
		"result": "mesa_trabalho",
		"amount": 1,
		"pattern": ["madeira", "madeira", "madeira", "madeira"]
	},
	{
		"result": "elixir_vital",
		"amount": 1,
		"shapeless": {"fungo_curativo": 1, "essencia_azul": 1}
	}
]

# Cada slot é {} (vazio) ou {"id": String, "amount": int}
var slots: Array[Dictionary] = []
var craft_grid: Array[Dictionary] = []
var selected_slot: int = 0

var _icon_cache: Dictionary = {}


func _ready() -> void:
	reset_starter_items()


func reset_starter_items() -> void:
	slots.clear()
	for i in range(TOTAL_SLOTS):
		slots.append({})
	craft_grid.clear()
	for i in range(CRAFT_SIZE):
		craft_grid.append({})
	slots[0] = {"id": "wooden_sword", "amount": 1}
	slots[1] = {"id": "elixir_vital", "amount": 3}
	slots[2] = {"id": "fungo_curativo", "amount": 2}
	slots[3] = {"id": "essencia_azul", "amount": 2}
	selected_slot = 0
	inventory_changed.emit()
	slot_selected.emit(selected_slot)


# ---------------------------------------------------------------- slots básicos

func select_slot(index: int) -> void:
	if index < 0 or index >= HOTBAR_SIZE:
		return
	selected_slot = index
	slot_selected.emit(selected_slot)


func get_slot(index: int) -> Dictionary:
	if index < 0 or index >= TOTAL_SLOTS:
		return {}
	return slots[index]


func get_selected_item() -> Dictionary:
	return get_slot(selected_slot)


func get_item_info(item_id: String) -> Dictionary:
	return ITEM_DB.get(item_id, {})


func get_item_count(item_id: String) -> int:
	var total := 0
	for slot in slots:
		if not slot.is_empty() and slot["id"] == item_id:
			total += int(slot["amount"])
	return total


func can_add_item(item_id: String, amount: int = 1) -> bool:
	if not ITEM_DB.has(item_id) or amount <= 0:
		return false
	var max_stack: int = int(ITEM_DB[item_id]["max_stack"])
	var space := 0
	for slot in slots:
		if slot.is_empty():
			space += max_stack
		elif slot["id"] == item_id:
			space += max_stack - int(slot["amount"])
		if space >= amount:
			return true
	return false


func add_item(item_id: String, amount: int = 1) -> bool:
	if not ITEM_DB.has(item_id) or amount <= 0:
		return false

	var max_stack: int = int(ITEM_DB[item_id]["max_stack"])
	var remaining := amount

	for i in range(TOTAL_SLOTS):
		if not slots[i].is_empty() and slots[i]["id"] == item_id:
			var space := max_stack - int(slots[i]["amount"])
			if space > 0:
				var to_add := mini(space, remaining)
				slots[i]["amount"] = int(slots[i]["amount"]) + to_add
				remaining -= to_add
				if remaining <= 0:
					inventory_changed.emit()
					return true

	for i in range(TOTAL_SLOTS):
		if slots[i].is_empty():
			var to_add := mini(max_stack, remaining)
			slots[i] = {"id": item_id, "amount": to_add}
			remaining -= to_add
			if remaining <= 0:
				inventory_changed.emit()
				return true

	if remaining < amount:
		inventory_changed.emit()
	return remaining <= 0


func remove_item_by_id(item_id: String, amount: int = 1) -> bool:
	if get_item_count(item_id) < amount:
		return false

	var remaining := amount
	for i in range(TOTAL_SLOTS):
		if not slots[i].is_empty() and slots[i]["id"] == item_id:
			var current := int(slots[i]["amount"])
			if current <= remaining:
				remaining -= current
				slots[i] = {}
			else:
				slots[i]["amount"] = current - remaining
				remaining = 0
			if remaining <= 0:
				break

	inventory_changed.emit()
	return true


func consume_selected_item() -> bool:
	var item := slots[selected_slot]
	if item.is_empty():
		return false

	var new_amount := int(item["amount"]) - 1
	if new_amount <= 0:
		slots[selected_slot] = {}
	else:
		slots[selected_slot]["amount"] = new_amount

	inventory_changed.emit()
	return true


func swap_slots(idx_a: int, idx_b: int) -> void:
	if idx_a < 0 or idx_a >= TOTAL_SLOTS or idx_b < 0 or idx_b >= TOTAL_SLOTS:
		return
	if idx_a == idx_b:
		return

	var item_a := slots[idx_a]
	var item_b := slots[idx_b]

	if not item_a.is_empty() and not item_b.is_empty() and item_a["id"] == item_b["id"]:
		var max_stack: int = ITEM_DB[item_a["id"]]["max_stack"]
		var space := max_stack - int(item_b["amount"])
		if space > 0:
			var move := mini(space, int(item_a["amount"]))
			slots[idx_b]["amount"] = int(item_b["amount"]) + move
			var left := int(item_a["amount"]) - move
			if left <= 0:
				slots[idx_a] = {}
			else:
				slots[idx_a]["amount"] = left
			inventory_changed.emit()
			return

	slots[idx_a] = item_b
	slots[idx_b] = item_a
	inventory_changed.emit()


func take_from_slot(index: int) -> Dictionary:
	if index < 0 or index >= TOTAL_SLOTS:
		return {}
	var stack := slots[index]
	slots[index] = {}
	inventory_changed.emit()
	return stack


func set_slot(index: int, stack: Dictionary) -> void:
	if index < 0 or index >= TOTAL_SLOTS:
		return
	slots[index] = stack
	inventory_changed.emit()


func place_in_slot(index: int, stack: Dictionary) -> Dictionary:
	if index < 0 or index >= TOTAL_SLOTS or stack.is_empty():
		return stack

	var current := slots[index]
	if current.is_empty():
		slots[index] = stack
		inventory_changed.emit()
		return {}

	if current["id"] == stack["id"]:
		var max_stack: int = ITEM_DB[stack["id"]]["max_stack"]
		var space := max_stack - int(current["amount"])
		if space > 0:
			var move := mini(space, int(stack["amount"]))
			slots[index]["amount"] = int(current["amount"]) + move
			var left := int(stack["amount"]) - move
			inventory_changed.emit()
			if left <= 0:
				return {}
			return {"id": stack["id"], "amount": left}

	slots[index] = stack
	inventory_changed.emit()
	return current


# ---------------------------------------------------------------- crafting 2x2

func get_craft_grid() -> Array[Dictionary]:
	return craft_grid


func set_craft_slot(index: int, stack: Dictionary) -> void:
	if index < 0 or index >= CRAFT_SIZE:
		return
	craft_grid[index] = stack
	inventory_changed.emit()


func take_craft_slot(index: int) -> Dictionary:
	if index < 0 or index >= CRAFT_SIZE:
		return {}
	var stack := craft_grid[index]
	craft_grid[index] = {}
	inventory_changed.emit()
	return stack


func get_craft_result() -> Dictionary:
	for recipe in RECIPES:
		if recipe.has("pattern"):
			var ok := true
			for i in range(CRAFT_SIZE):
				var expected: String = recipe["pattern"][i]
				var slot := craft_grid[i]
				if expected == "":
					if not slot.is_empty():
						ok = false
						break
				elif slot.is_empty() or slot["id"] != expected:
					ok = false
					break
			if ok:
				return {"id": recipe["result"], "amount": int(recipe["amount"])}
		else:
			var need: Dictionary = recipe["shapeless"]
			var counts := {}
			var total := 0
			for slot in craft_grid:
				if slot.is_empty():
					continue
				counts[slot["id"]] = int(counts.get(slot["id"], 0)) + 1
				total += 1
			var need_total := 0
			var ok := true
			for id in need:
				need_total += int(need[id])
				if int(counts.get(id, 0)) < int(need[id]):
					ok = false
					break
			if ok and total == need_total:
				return {"id": recipe["result"], "amount": int(recipe["amount"])}
	return {}


func craft_from_grid() -> Dictionary:
	var result := get_craft_result()
	if result.is_empty():
		return {}
	if not can_add_item(result["id"], result["amount"]):
		return {}

	for i in range(CRAFT_SIZE):
		if craft_grid[i].is_empty():
			continue
		var left := int(craft_grid[i]["amount"]) - 1
		if left <= 0:
			craft_grid[i] = {}
		else:
			craft_grid[i]["amount"] = left

	add_item(result["id"], int(result["amount"]))
	item_crafted.emit(result["id"])
	return result


func return_craft_grid() -> bool:
	for slot in craft_grid:
		if not slot.is_empty():
			if not can_add_item(slot["id"], int(slot["amount"])):
				return false
	for i in range(CRAFT_SIZE):
		var slot := craft_grid[i]
		if slot.is_empty():
			continue
		add_item(slot["id"], int(slot["amount"]))
		craft_grid[i] = {}
	inventory_changed.emit()
	return true


func clear_craft_grid() -> void:
	for i in range(CRAFT_SIZE):
		craft_grid[i] = {}
	inventory_changed.emit()


# Compatibilidade com o botão antigo de elixir.
func can_craft_elixir_vital() -> bool:
	return get_item_count("fungo_curativo") >= 1 and get_item_count("essencia_azul") >= 1


func craft_elixir_vital() -> bool:
	if not can_craft_elixir_vital():
		return false
	if not can_add_item("elixir_vital", 1):
		return false
	remove_item_by_id("fungo_curativo", 1)
	remove_item_by_id("essencia_azul", 1)
	add_item("elixir_vital", 1)
	item_crafted.emit("elixir_vital")
	return true


# ---------------------------------------------------------------- ícones (pixel art)

func get_item_icon(item_id: String) -> Texture2D:
	if _icon_cache.has(item_id):
		return _icon_cache[item_id]
	var texture := _build_icon(item_id)
	_icon_cache[item_id] = texture
	return texture


func _build_icon(item_id: String) -> Texture2D:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var info := get_item_info(item_id)
	var base: Color = info.get("color", Color(0.7, 0.7, 0.7))

	match item_id:
		"wooden_sword":
			_rect(img, 6, 22, 4, 6, Color(0.32, 0.2, 0.1))
			_rect(img, 4, 20, 10, 3, Color(0.4, 0.26, 0.12))
			_rect(img, 9, 19, 4, 3, Color(0.5, 0.34, 0.16))
			for i in range(14):
				_rect(img, 11 + i, 18 - i, 2, 2, Color(0.85, 0.68, 0.36))
				_rect(img, 12 + i, 18 - i, 1, 2, Color(0.68, 0.5, 0.24))
			_rect(img, 24, 4, 3, 3, Color(0.95, 0.86, 0.6))
		"elixir_vital":
			_rect(img, 12, 5, 8, 4, Color(0.36, 0.24, 0.12))
			_rect(img, 13, 9, 6, 3, Color(0.8, 0.9, 0.95))
			_rect(img, 10, 12, 12, 15, Color(0.1, 0.65, 0.8))
			_rect(img, 12, 14, 8, 11, Color(0.25, 0.95, 1.0))
			_rect(img, 14, 16, 2, 6, Color(1, 1, 1, 0.55))
		"fungo_curativo":
			_rect(img, 14, 15, 4, 12, Color(0.92, 0.88, 0.78))
			_rect(img, 8, 9, 16, 7, Color(0.88, 0.2, 0.16))
			_rect(img, 10, 7, 12, 3, Color(0.95, 0.32, 0.24))
			_rect(img, 11, 11, 3, 3, Color(0.98, 0.85, 0.8))
			_rect(img, 19, 13, 2, 2, Color(0.98, 0.85, 0.8))
		"essencia_azul":
			_rect(img, 15, 14, 2, 13, Color(0.22, 0.6, 0.25))
			_rect(img, 9, 7, 7, 7, Color(0.25, 0.6, 1.0))
			_rect(img, 16, 7, 7, 7, Color(0.3, 0.72, 1.0))
			_rect(img, 12, 12, 8, 6, Color(0.4, 0.85, 1.0))
			_rect(img, 14, 14, 4, 3, Color(1, 1, 1, 0.85))
		"madeira":
			_rect(img, 5, 5, 22, 22, Color(0.45, 0.29, 0.14))
			_rect(img, 7, 7, 18, 18, Color(0.58, 0.38, 0.19))
			_rect(img, 9, 9, 14, 14, Color(0.5, 0.32, 0.15))
			_rect(img, 12, 12, 8, 8, Color(0.66, 0.45, 0.23))
			_rect(img, 15, 15, 3, 3, Color(0.78, 0.56, 0.3))
			_rect(img, 7, 7, 18, 2, Color(0.7, 0.5, 0.28))
		"terra":
			_rect(img, 5, 5, 22, 22, Color(0.38, 0.27, 0.14))
			_rect(img, 5, 5, 22, 6, Color(0.3, 0.6, 0.26))
			_rect(img, 8, 14, 4, 3, Color(0.32, 0.22, 0.12))
			_rect(img, 17, 19, 5, 3, Color(0.32, 0.22, 0.12))
			_rect(img, 13, 10, 3, 2, Color(0.5, 0.36, 0.2))
		"pedra":
			_rect(img, 5, 5, 22, 22, Color(0.46, 0.48, 0.52))
			_rect(img, 7, 7, 18, 18, Color(0.56, 0.58, 0.62))
			_rect(img, 9, 10, 4, 4, Color(0.4, 0.42, 0.46))
			_rect(img, 18, 8, 3, 5, Color(0.4, 0.42, 0.46))
			_rect(img, 14, 18, 6, 3, Color(0.4, 0.42, 0.46))
			_rect(img, 8, 20, 3, 2, Color(0.65, 0.67, 0.7))
		"mesa_trabalho":
			_rect(img, 4, 7, 24, 18, Color(0.5, 0.32, 0.14))
			_rect(img, 4, 7, 24, 4, Color(0.68, 0.46, 0.22))
			_rect(img, 7, 13, 18, 9, Color(0.42, 0.27, 0.12))
			_rect(img, 13, 13, 2, 9, Color(0.3, 0.19, 0.09))
			_rect(img, 7, 17, 18, 2, Color(0.3, 0.19, 0.09))
			_rect(img, 9, 25, 3, 4, Color(0.36, 0.23, 0.1))
			_rect(img, 20, 25, 3, 4, Color(0.36, 0.23, 0.1))
		_:
			_rect(img, 6, 6, 20, 20, base)
			_rect(img, 9, 9, 14, 14, base.lightened(0.18))
	return ImageTexture.create_from_image(img)


func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for px in range(x, x + w):
		if px < 0 or px >= 32:
			continue
		for py in range(y, y + h):
			if py < 0 or py >= 32:
				continue
			img.set_pixel(px, py, color)
