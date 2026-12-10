class_name Recipe
extends Resource
## A whole recipe as data: an ordered list of steps plus its feedback texts.
## Save one as a .tres file (see data/recipes/) and give it to a RecipeManager.
## The texts come from content/<country>.md.

## Unique recipe id. The passport stores stamps under this id, e.g. &"pierogi_ruskie".
@export var id: StringName = &""

@export var display_name: String = ""
@export var country: String = ""

## Target time in seconds. Finishing within it costs no time penalty when scoring.
@export var par_time: float = 240.0

@export var steps: Array[RecipeStep] = []

@export_group("Feedback")
## What the guide says after a mistake. Keys are the mistake names passed to
## RecipeManager.report_mistake() (for example "burst"), values are the message.
@export var mistake_messages: Dictionary = {}
@export_multiline var tip_three_stars: String = ""
@export_multiline var tip_two_stars: String = ""
@export_multiline var tip_one_star: String = ""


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


## The guide's message for a mistake, or "" if the recipe has none for it.
func get_mistake_message(reason: StringName) -> String:
	return String(mistake_messages.get(String(reason), ""))


## The result card tip for a star rating (1 to 3).
func get_tip(stars: int) -> String:
	match stars:
		3:
			return tip_three_stars
		2:
			return tip_two_stars
	return tip_one_star


## The result card tip for a finished run. A burst or overcooked dumpling gets the matching
## advice, because the star tips only talk about sealing and squeezing.
func get_tip_for(result: RecipeResult) -> String:
	for reason in [&"burst", &"opened", &"overcooked"]:
		if result.mistakes.has(reason):
			var message := get_mistake_message(reason)
			if message != "":
				return message
	return get_tip(result.stars)
