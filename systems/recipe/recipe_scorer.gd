class_name RecipeScorer
extends Node
## Turns a finished recipe into a score and a 3-star rating, and records it in the passport.
##
## Add it next to a RecipeManager and point "manager" at it. It counts the mistakes
## reported during the run and, when the recipe is completed, works out:
##   score = 100 - penalty for each mistake - a time penalty if slower than par_time
##   stars = 3 if score >= three_star_min, 2 if score >= two_star_min, otherwise 1
## Then a burst dumpling caps it at 1 star, an overcooked one at 2, and both give 0 stars
## (the game still finishes, there is just no stamp).
## Then it stores the stars with PassportData and emits result_ready for the UI.

## The recipe is finished and scored. The result is already in the passport.
signal result_ready(result: RecipeResult)

## Path to the RecipeManager node, e.g. ../RecipeManager.
@export var manager_path: NodePath
## Save the result to PassportData (turn off to score without touching the passport).
@export var award_to_passport: bool = true
## Points lost for a mistake that has no entry in penalties.
@export var default_penalty: int = 10
## Points lost per mistake reason. Keys are plain strings matching the reason names.
@export var penalties: Dictionary = {
	"burst": 30,
	"opened": 30,
	"overcooked": 25,
	"undercooked": 25,
	"not_squeezed": 25,
}
## Most points the time penalty can take off. Reached when taking twice par_time.
@export var max_time_penalty: int = 20
@export var three_star_min: int = 85
@export var two_star_min: int = 60

var manager: RecipeManager

var _mistakes: Array[StringName] = []


func _ready() -> void:
	if manager == null and not manager_path.is_empty():
		manager = get_node_or_null(manager_path) as RecipeManager
	if manager != null:
		bind(manager)
	else:
		push_warning("RecipeScorer: no RecipeManager found. Set manager_path.")


## Starts listening to a manager. Called by itself if "manager" is set in the editor.
func bind(new_manager: RecipeManager) -> void:
	if manager != null:
		if manager.recipe_started.is_connected(_on_recipe_started):
			manager.recipe_started.disconnect(_on_recipe_started)
		if manager.mistake_made.is_connected(_on_mistake_made):
			manager.mistake_made.disconnect(_on_mistake_made)
		if manager.recipe_completed.is_connected(_on_recipe_completed):
			manager.recipe_completed.disconnect(_on_recipe_completed)

	manager = new_manager
	if manager == null:
		return
	manager.recipe_started.connect(_on_recipe_started)
	manager.mistake_made.connect(_on_mistake_made)
	manager.recipe_completed.connect(_on_recipe_completed)


## Works out the score for a run. Does not touch the passport.
func calculate(recipe: Recipe, mistakes: Array[StringName], elapsed_seconds: float) -> RecipeResult:
	var score := 100
	for reason in mistakes:
		score -= int(penalties.get(String(reason), default_penalty))

	if recipe.par_time > 0.0 and elapsed_seconds > recipe.par_time:
		var overtime := (elapsed_seconds - recipe.par_time) / recipe.par_time
		score -= int(clampf(overtime * max_time_penalty, 0.0, float(max_time_penalty)))
	score = clampi(score, 0, 100)

	var stars := 1
	if score >= three_star_min:
		stars = 3
	elif score >= two_star_min:
		stars = 2

	# A burst dumpling and an overcooked one cap the stars, whatever else went right.
	var burst := mistakes.has(&"burst") or mistakes.has(&"opened")
	var overcooked := mistakes.has(&"overcooked")
	if burst and overcooked:
		stars = 0
	elif burst:
		stars = mini(stars, 1)
	elif overcooked:
		stars = mini(stars, 2)

	var result := RecipeResult.new()
	result.recipe_id = recipe.id
	result.score = score
	result.stars = stars
	result.mistakes = mistakes.duplicate()
	result.elapsed_seconds = elapsed_seconds
	return result


func _on_recipe_started(_recipe: Recipe) -> void:
	_mistakes.clear()


func _on_mistake_made(reason: StringName, _step: RecipeStep) -> void:
	_mistakes.append(reason)


func _on_recipe_completed(recipe: Recipe) -> void:
	var result := calculate(recipe, _mistakes, manager.elapsed_seconds())
	if award_to_passport:
		result.new_stamp = PassportData.record_result(recipe.id, result.stars)
	result_ready.emit(result)
