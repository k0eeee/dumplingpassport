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
			if reason != &"":
				_manager.report_mistake(reason)
	_manager.complete_step(step_id)


## The Cookable that is the snapped object, or somewhere inside it.
func _find_cookable(what: Node3D) -> Cookable:
	for candidate in get_tree().get_nodes_in_group(&"cookable"):
		var cookable := candidate as Cookable
		if cookable != null and (cookable == what or what.is_ancestor_of(cookable)):
			return cookable
	return null
