class_name SnapStepTrigger
extends Node
## Completes a recipe step when something is snapped into an XR Tools snap zone.
##
## Drop it into the kitchen scene next to a snap zone and fill in two paths and a step
## id in the Inspector. For example, the plate's snap zone with step "serve".
##
## With report_cook_mistake on, a dumpling that is still raw, or burnt, costs points:
## the mistake is reported just before the step is completed. Use it for the plate.

## Path to the XRToolsSnapZone.
@export var snap_zone_path: NodePath
## Path to the RecipeManager. Leave empty to find the one in the scene by itself.
@export var manager_path: NodePath
## The step to complete, e.g. "serve". It is ignored if that is not the current step.
@export var step_id: StringName = &""
## Report "undercooked" or "overcooked" if the snapped dumpling is not cooked well.
@export var report_cook_mistake: bool = false

var _manager: RecipeManager


func _ready() -> void:
	if not manager_path.is_empty():
		_manager = get_node_or_null(manager_path) as RecipeManager
	if _manager == null:
		_manager = RecipeManager.find_in(get_tree())

	var zone := get_node_or_null(snap_zone_path)
	if zone == null or not zone.has_signal("has_picked_up"):
		push_warning("SnapStepTrigger: snap_zone_path must point at an XRToolsSnapZone.")
		return
	zone.connect("has_picked_up", _on_snapped)


func _on_snapped(what: Node3D) -> void:
	if _manager == null:
		return
	if report_cook_mistake:
		var cookable := _find_cookable(what)
		if cookable != null:
			var reason := cookable.get_cook_mistake()
			if reason == &"undercooked":
				# Still raw: tell the player once, then give it back to cook some more.
				if not what.has_meta(&"told_undercooked"):
					what.set_meta(&"told_undercooked", true)
					_manager.report_mistake(reason)
				_hand_back.call_deferred(what)
				return
			if reason != &"":
				_manager.report_mistake(reason)
	_manager.complete_step(step_id)


## Takes the object out of the snap zone and puts it down beside it, so it can be cooked more.
func _hand_back(what: Node3D) -> void:
	var zone := get_node_or_null(snap_zone_path) as XRToolsSnapZone
	if zone == null or not is_instance_valid(what):
		return
	zone.drop_object()
	var away := what.global_position - zone.global_position
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else Vector3(0.0, 0.0, 1.0)
	what.global_position = zone.global_position + away * 0.3 + Vector3(0.0, 0.05, 0.0)
	if what is RigidBody3D:
		(what as RigidBody3D).linear_velocity = Vector3.ZERO
	zone.enabled = false
	await get_tree().create_timer(1.0).timeout
	if is_instance_valid(zone):
		zone.enabled = true


## The Cookable that is the snapped object, or somewhere inside it.
func _find_cookable(what: Node3D) -> Cookable:
	for candidate in get_tree().get_nodes_in_group(&"cookable"):
		var cookable := candidate as Cookable
		if cookable != null and (cookable == what or what.is_ancestor_of(cookable)):
			return cookable
	return null
