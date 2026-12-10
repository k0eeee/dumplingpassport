class_name SlottedSpoon
extends Node3D
## Lets the player lift a cooking dumpling out of the water with the slotted spoon.
##
## Add it as a child of the slotted spoon pickable, with an Area3D called "ScoopZone"
## over the bowl of the spoon. Hold the spoon with its bowl in the water around a dumpling
## and the dumpling rides on the spoon. Tip the spoon, drop it, or hold it over the
## plate (a snap zone) and the dumpling is let go there.

## Where the carried dumpling sits, in spoon space.
@export var carry_offset: Vector3 = Vector3(0.0, 0.06, 0.0)
## The spoon has to tip this far before the dumpling slides off.
@export var tip_angle_degrees: float = 55.0
## Dumplings that are in one of these groups can be lifted.
@export var dumpling_groups: Array[StringName] = [&"pierogi", &"cepelinai"]

var _spoon: XRToolsPickable
var _zone: Area3D
var _carried: XRToolsPickable


func _ready() -> void:
	_spoon = get_parent() as XRToolsPickable
	_zone = get_node_or_null("ScoopZone") as Area3D
	if _spoon == null or _zone == null:
		push_warning("SlottedSpoon: needs a pickable parent and an Area3D called ScoopZone.")
		set_physics_process(false)
		return
	_spoon.dropped.connect(_on_spoon_dropped)


func _physics_process(_delta: float) -> void:
	if _carried != null:
		_carry_step()
		return
	if not _spoon.is_picked_up():
		return
	for body in _zone.get_overlapping_bodies():
		if _can_lift(body):
			_start_carrying(body as XRToolsPickable)
			return


func _carry_step() -> void:
	if not is_instance_valid(_carried) or _carried.is_picked_up():
		_carried = null  # grabbed by a hand or snapped somewhere else
		return
	var tilt_limit := cos(deg_to_rad(tip_angle_degrees))
	if _spoon.global_transform.basis.y.dot(Vector3.UP) < tilt_limit:
		_let_go()
		return
	var yaw := _spoon.global_transform.basis.get_euler().y
	_carried.global_transform = Transform3D(
		Basis(Vector3.UP, yaw), _spoon.to_global(carry_offset)
	)
	if _snap_zone_near(_carried) != null:
		_let_go()


func _can_lift(body: Node3D) -> bool:
	var item := body as XRToolsPickable
	if item == null or item == _spoon or item.is_picked_up():
		return false
	var is_dumpling := false
	for group in dumpling_groups:
		if item.is_in_group(group):
			is_dumpling = true
	if not is_dumpling:
		return false
	for candidate in get_tree().get_nodes_in_group(&"cookable"):
		var cookable := candidate as Cookable
		if cookable != null and cookable.is_cooking and item.is_ancestor_of(cookable):
			return true
	return false


func _start_carrying(item: XRToolsPickable) -> void:
	_carried = item
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	item.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	item.freeze = true


func _let_go() -> void:
	var item := _carried
	_carried = null
	if not is_instance_valid(item):
		return
	item.freeze = false
	var zone := _snap_zone_near(item)
	if zone != null:
		zone.pick_up_object(item)


func _on_spoon_dropped(_pickable: Variant) -> void:
	if _carried != null:
		_let_go()


## A free snap zone that wants this item and is close enough to take it (the plate).
func _snap_zone_near(item: Node3D) -> XRToolsSnapZone:
	for node in get_tree().root.find_children("*", "XRToolsSnapZone", true, false):
		var zone := node as XRToolsSnapZone
		if zone == null or not zone.enabled or zone.has_snapped_object():
			continue
		if zone.snap_require.is_empty() or not item.is_in_group(zone.snap_require):
			continue
		if zone.global_position.distance_to(item.global_position) <= zone.grab_distance + 0.1:
			return zone
	return null
