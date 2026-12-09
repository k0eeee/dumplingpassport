class_name ItemResetter
extends Node
## Puts things that fell off the table back where they started, without touching the recipe.
##
## It remembers where every pickable item was when the kitchen loaded. When reset_items() is
## called (the "Put items back" button on the settings panel) every item that is not in a hand,
## and that has fallen or been thrown off the table, goes back to its starting spot. Items that
## were used up (hidden by a step) stay away, and the recipe progress is never changed.

const GROUP := &"item_resetter"

## Anything lower than this has fallen through or off the table, in metres (table top is 0.75).
@export var lowest_ok_height: float = 0.7
## Anything further than this from the middle of the table counts as off the table, in metres.
@export var furthest_ok_distance: float = 0.9
## Middle of the table, in the kitchen's own coordinates (x and z only).
@export var table_centre: Vector2 = Vector2(0.0, -0.6)

var _start_transforms: Dictionary = {}  # pickable -> Transform3D


func _ready() -> void:
	add_to_group(GROUP)
	_remember.call_deferred()


## Called by the settings panel. Returns how many items were put back.
func reset_items() -> int:
	var moved := 0
	for item in _start_transforms.keys():
		var pickable := item as XRToolsPickable
		if not is_instance_valid(pickable):
			continue
		if not pickable.visible or pickable.is_picked_up() or not _is_off_table(pickable):
			continue
		pickable.global_transform = _start_transforms[item]
		pickable.linear_velocity = Vector3.ZERO
		pickable.angular_velocity = Vector3.ZERO
		moved += 1
	print("[reset] put %d items back" % moved)
	return moved


func _is_off_table(item: Node3D) -> bool:
	var pos := item.global_position
	if pos.y < lowest_ok_height:
		return true
	return Vector2(pos.x, pos.z).distance_to(table_centre) > furthest_ok_distance


func _remember() -> void:
	var scene := get_tree().current_scene
	if scene != null:
		_collect(scene)
	print("[reset] remembered %d items" % _start_transforms.size())


func _collect(node: Node) -> void:
	if node is XRToolsPickable:
		var pickable := node as XRToolsPickable
		_start_transforms[node] = pickable.global_transform
		# Thin things (wrappers, dumplings) used to slip through floors when moved quickly.
		pickable.continuous_cd = true
	for child in node.get_children():
		_collect(child)
