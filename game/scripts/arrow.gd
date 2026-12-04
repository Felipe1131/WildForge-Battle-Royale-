extends Area3D

@export var speed := 15.0
@export var damage := 12

var direction := Vector3.FORWARD
var shooter: Node = null
var lifetime := 5.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func setup(dir: Vector3, from_node: Node) -> void:
	direction = dir.normalized()
	shooter = from_node
	if direction.length_squared() > 0.001:
		look_at(global_position + direction, Vector3.UP)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body == shooter:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
	elif body is StaticBody3D:
		queue_free()
