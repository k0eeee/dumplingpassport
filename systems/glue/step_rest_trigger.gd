class_name StepRestTrigger
extends Area3D
## Completes a recipe step once something from a group has been sitting in this area for a while.
##
## Unlike StepTouchTrigger it does not need to see the object arrive, so it still works when the
## object was already there before the step started (the lid resting on the steamer, a garnish
## left on the plate). Held objects count too.

## The recipe step to complete, e.g. "close_lid".
@export var step_id: StringName = &""
## Only things in this group count, e.g. "steamer_lid".
@export var toucher_group: StringName = &""
## How long it has to stay here, in seconds.
@export var hold_seconds: float = 0.5

var _time: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0xFFFFF  # notice bodies on every layer
	monitoring = true


func _physics_process(delta: float) -> void:
	var manager := RecipeManager.find_in(get_tree())
	if manager == null:
		return
	var step := manager.current_step()
	if step == null or step.id != step_id:
		_time = 0.0
		return
	for body in get_overlapping_bodies():
		if toucher_group.is_empty() or body.is_in_group(toucher_group):
			_time += delta
			if _time >= hold_seconds:
				_time = 0.0
				manager.complete_step(step_id)
			return
	_time = 0.0
