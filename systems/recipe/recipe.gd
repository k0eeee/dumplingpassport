class_name Recipe
extends Resource
## A whole recipe as data: an ordered list of steps plus a few scoring settings.
## Save one as a .tres file (see data/recipes/) and give it to a RecipeManager.

## Unique recipe id. The passport stores stamps under this id, e.g. &"pierogi_ruskie".
@export var id: StringName = &""

@export var display_name: String = ""
@export var country: String = ""

## Target time in seconds. Finishing within it costs no time penalty when scoring.
@export var par_time: float = 240.0

@export var steps: Array[RecipeStep] = []


func step_count() -> int:
	return steps.size()


## Returns the step at index, or null if the index is out of range.
func get_step(index: int) -> RecipeStep:
	if index < 0 or index >= steps.size():
		return null
	return steps[index]


## Returns the index of the step with this id, or -1 if there is none.
func find_step_index(step_id: StringName) -> int:
	for i in steps.size():
		if steps[i] != null and steps[i].id == step_id:
			return i
	return -1
