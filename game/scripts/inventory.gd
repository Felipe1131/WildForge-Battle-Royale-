extends Node

signal inventory_changed
signal slot_selected(index: int)
signal item_crafted(item_id: String)

const HOTBAR_SIZE := 9
const TOTAL_SLOTS := 27

const ITEM_DB := {
	"wooden_sword": {
		"name": "Espada de Madeira",
		"short_name": "Espada",
		"type": "weapon",
		"damage": 20,
		"max_stack": 1,
		"color": Color(0.68, 0.45, 0.22),
		"description": "Espada inicial de madeira. Causa 20 de dano."
	},
	"elixir_vital": {
		"name": "Elixir Vital",
		"short_name": "Elixir",
		"type": "consumable",
		"heal": 15,
		"max_stack": 16,
		"color": Color(0.15, 0.9, 0.95),
		"description": "Clique direito para recuperar 15 HP instantaneamente."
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
	}
}

# Cada slot é {} (vazio) ou {"id": String, "amount": int}
var slots: Array[Dictionary] = []
var selected_slot: int = 0


func _ready() -> void:
	reset_starter_items()


func reset_starter_items() -> void:
	slots.clear()
	for i in range(TOTAL_SLOTS):
		slots.append({})
	slots[0] = {"id": "wooden_sword", "amount": 1}
	slots[1] = {"id": "elixir_vital", "amount": 3}
	slots[2] = {"id": "fungo_curativo", "amount": 2}
	slots[3] = {"id": "essencia_azul", "amount": 2}
	selected_slot = 0
	inventory_changed.emit()
	slot_selected.emit(selected_slot)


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


func add_item(item_id: String, amount: int = 1) -> bool:
	if not ITEM_DB.has(item_id) or amount <= 0:
		return false

	var max_stack: int = ITEM_DB[item_id]["max_stack"]
	var remaining := amount

	# 1. Tenta empilhar em slots existentes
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

	# 2. Tenta colocar em slots vazios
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


func get_item_count(item_id: String) -> int:
	var total := 0
	for slot in slots:
		if not slot.is_empty() and slot["id"] == item_id:
			total += int(slot["amount"])
	return total


func swap_slots(idx_a: int, idx_b: int) -> void:
	if idx_a < 0 or idx_a >= TOTAL_SLOTS or idx_b < 0 or idx_b >= TOTAL_SLOTS:
		return
	if idx_a == idx_b:
		return

	var item_a := slots[idx_a]
	var item_b := slots[idx_b]

	# Se forem do mesmo tipo e empilháveis, junta eles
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


func can_craft_elixir_vital() -> bool:
	return get_item_count("fungo_curativo") >= 1 and get_item_count("essencia_azul") >= 1


func craft_elixir_vital() -> bool:
	if not can_craft_elixir_vital():
		return false
	if not add_item("elixir_vital", 1):
		return false
	remove_item_by_id("fungo_curativo", 1)
	remove_item_by_id("essencia_azul", 1)
	item_crafted.emit("elixir_vital")
	return true
