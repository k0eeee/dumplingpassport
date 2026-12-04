class_name RecipeManager
extends Node
## Walks through a Recipe one step at a time and announces progress with signals.
##
## Interaction code (grab, fold, snap zones) only has to call complete_step() when
## the player finishes something. Everything else (guide hints, score, UI) listens
## to the signals and never needs to know how the step was done.
##
##   manager.start(preload("res://data/recipes/pierogi_ruskie.tres"))
##   manager.complete_step(&"fold_seal")   # ignored unless that is the current step

## A new run began. Fired before the first step_started.
signal recipe_started(recipe: Recipe)
## A step became the current step.
signal step_started(index: int, step: RecipeStep)
## The player finished the current step.
signal step_completed(index: int, step: RecipeStep)
## The last step was completed.
signal recipe_completed(recipe: Recipe)
## Something went wrong (dough too dry, dumpling burst...). The scorer counts these.
signal mistake_made(reason: StringName, step: RecipeStep)

@export var recipe: Recipe
## Start the recipe as soon as the node is ready.
@export var auto_start: bool = false

## Index of the current step, or -1 before the first start.
var current_index: int = -1
var running: bool = false
var finished: bool = false

var _start_msec: int = -1
var _end_msec: int = -1


## The RecipeManager of the current scene, for scripts that have no path to it:
##   var manager := RecipeManager.find_in(get_tree())
static func find_in(tree: SceneTree) -> RecipeManager:
	return tree.get_first_node_in_group(&"recipe_manager") as RecipeManager


func _ready() -> void:
	add_to_group(&"recipe_manager")
	if auto_start and recipe != null:
		start()


## Starts (or restarts) a run. Pass a recipe to switch to a different one.
func start(new_recipe: Recipe = null) -> void:
	if new_recipe != null:
		recipe = new_recipe
	if recipe == null or recipe.step_count() == 0:
		push_error("RecipeManager: no recipe set, or the recipe has no steps.")
		return
	running = true
	finished = false
	_start_msec = Time.get_ticks_msec()
	_end_msec = -1
	current_index = 0
	recipe_started.emit(recipe)
	step_started.emit(current_index, current_step())


func restart() -> void:
	start()


## Marks the current step as done and moves on to the next one.
## If step_id is given and is not the current step, nothing happens and false is
## returned, so a late or repeated signal from an earlier step cannot skip ahead.
func complete_step(step_id: StringName = &"") -> bool:
	var step := current_step()
	if step == null:
		return false
	if step_id != &"" and step_id != step.id:
		return false

	var done_index := current_index
	var is_last := done_index + 1 >= recipe.step_count()
	if is_last:
		running = false
		finished = true
		_end_msec = Time.get_ticks_msec()
	else:
		current_index = done_index + 1

	step_completed.emit(done_index, step)
	if is_last:
		recipe_completed.emit(recipe)
	else:
		step_started.emit(current_index, current_step())
	return true


## Records a mistake against the current step. Does nothing if no run is active.
func report_mistake(reason: StringName) -> void:
	if not running:
		return
	mistake_made.emit(reason, current_step())


## The step the player is on now, or null if no run is active.
func current_step() -> RecipeStep:
	if not running or recipe == null:
		return null
	return recipe.get_step(current_index)


## Seconds since the run started (stops counting when the recipe is finished).
func elapsed_seconds() -> float:
	if _start_msec < 0:
		return 0.0
	var end_msec := _end_msec if finished else Time.get_ticks_msec()
	return float(end_msec - _start_msec) / 1000.0
