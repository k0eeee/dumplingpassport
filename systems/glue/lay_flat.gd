class_name LayFlat
extends Node
## Puts a pickable back down flat when it is let go, keeping the way it was turned.
##
## Add it as a child of a pickable that should lie flat on the table (dough, wrappers).
## Those objects have their tilt locked so they would otherwise stay tilted forever.

## How long to wait after letting go, so a thrown object settles first.
@export var settle_seconds: float = 0.15


func _ready() -> void:
	var item := get_parent() as XRToolsPickable
	if item != null:
		item.dropped.connect(_on_dropped)


func _on_dropped(_pickable: Variant) -> void:
	await get_tree().create_timer(settle_seconds).timeout
	var item := get_parent() as XRToolsPickable
	if item == null or not is_instance_valid(item) or not item.is_inside_tree():
		return
	if item.is_picked_up():
		return
	var yaw := item.global_transform.basis.get_euler().y
	item.global_transform = Transform3D(Basis(Vector3.UP, yaw), item.global_position)
	item.angular_velocity = Vector3.ZERO
