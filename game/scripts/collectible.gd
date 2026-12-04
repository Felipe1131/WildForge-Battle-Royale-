extends Area3D

@export_enum("fungo_curativo", "essencia_azul") var item_id := "fungo_curativo"
@export var respawn_time := 8.0

var is_collected := false
var timer := 0.0

@onready var fungo_visual: Node3D = $FungoVisual
@onready var essencia_visual: Node3D = $EssenciaVisual
@onready var collider: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group("protected_above")
	_update_visual()


func _process(delta: float) -> void:
	if is_collected:
		timer -= delta
		if timer <= 0.0:
			is_collected = false
			visible = true
			collider.disabled = false
	else:
		# Rotação suave no visual para destacar no cenário
		if essencia_visual.visible:
			essencia_visual.rotate_y(delta * 1.2)


func _update_visual() -> void:
	fungo_visual.visible = (item_id == "fungo_curativo")
	essencia_visual.visible = (item_id == "essencia_azul")


func get_prompt_text() -> String:
	if is_collected:
		return ""
	var info := Inventory.get_item_info(item_id)
	return "[F] ou Clique Esq. para coletar %s" % info.get("name", item_id)


func collect() -> String:
	if is_collected:
		return ""

	if not Inventory.add_item(item_id, 1):
		return "Inventário cheio!"

	is_collected = true
	timer = respawn_time
	visible = false
	collider.disabled = true

	var info := Inventory.get_item_info(item_id)
	return "Coletou +1 %s" % info.get("name", item_id)
