class_name CookWatcher
extends Node
## Tells the recipe when the dumpling is boiled, and reports a burst as a mistake.
##
## Add it as a child of the pierogi pickable. It finds the Cookable inside by itself.

## The step to complete when the dumpling is cooked.
@export var step_id: StringName = &"boil"
## Report "burst" as a mistake when an unsealed dumpling bursts.
## Turn this off if Saule makes Cookable report it by itself.
@export var report_burst: bool = true

var _cookable: Cookable


func _ready() -> void:
	var cookable = _find_cookable(get_parent())
	_cookable = cookable
	if cookable == null:
		push_warning("CookWatcher: no Cookable found next to me.")
		return
	cookable.cook_state_changed.connect(_on_cook_state_changed)
	cookable.burst.connect(_on_burst)
	var manager := RecipeManager.find_in(get_tree())
	if manager != null:
		manager.step_started.connect(_on_step_started)


func _on_cook_state_changed(state: int) -> void:
	# Burnt counts as well, so a dumpling that cooked too long never blocks the recipe.
	if state == Cookable.CookState.COOKED or state == Cookable.CookState.BURNT:
		var manager := RecipeManager.find_in(get_tree())
		if manager != null:
			manager.complete_step(step_id)


## The step may start after the dumpling is already cooked (or burnt), so check then too.
func _on_step_started(_index: int, step: RecipeStep) -> void:
	if step.id == step_id and is_instance_valid(_cookable):
		if _cookable.state != Cookable.CookState.RAW:
			_on_cook_state_changed(_cookable.state)


func _on_burst() -> void:
	if not report_burst:
		return
	var manager := RecipeManager.find_in(get_tree())
	if manager != null:
		manager.report_mistake(_cookable.burst_mistake)


func _find_cookable(root: Node) -> Node:
	if root == null:
		return null
	if root is Cookable:
		return root
	for child in root.get_children():
		var found := _find_cookable(child)
		if found != null:
			return found
	return null
