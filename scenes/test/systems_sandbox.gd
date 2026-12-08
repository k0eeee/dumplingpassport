extends Node3D
## Keyboard test bench for the game systems. No headset needed: open this scene and press F6.
##
##   SPACE  finish the current recipe step      M  report a mistake
##   R      restart recipe + new dumpling       L  switch Polish / Lithuanian / Filipino recipe
##   S      seal / unseal the dumpling          C  put the dumpling in / out of the pot
##   H      heat the pot on / off               UP / DOWN  more / less water
##   Q      scoop filling with the spoon        T  tip the spoon onto the dough
##   B      refill the bowl                     F  use flour (puff + pile shrinks)
##   V      sparkle by hand                     G  hints on / off (challenge mode: the timer shows)
##   W      water drip (squeezing the cloth)
##   P      show / hide the passport page       X  wipe the passport
##
## Try: press S so the dumpling is sealed, C to drop it in, wait for it to turn golden
## (the cooking step completes by itself), C to take it out, then finish the rest with
## SPACE. Leave it unsealed to see it burst, or leave it in too long to burn it.

const RECIPE_PATHS: Array[String] = [
	"res://data/recipes/pierogi_ruskie.tres",
	"res://data/recipes/cepelinai.tres",
	"res://data/recipes/siomai.tres",
]
const PIEROGI_SCENE := preload("res://scenes/systems/cookable_pierogi.tscn")
const CEPELIN_SCENE := preload("res://scenes/systems/cookable_cepelinai.tscn")
const SIOMAI_SCENE := preload("res://scenes/interactables/cookable_siomai.tscn")
## The timer badge turns red after the recipe's par time. Real recipes take minutes, so
## the sandbox shortens it (this run only, nothing is saved) to make the red easy to see.
const SANDBOX_PAR_SECONDS := 20.0
const PIEROGI_REST_POSITION := Vector3(0.1, 0.75, 0.0)
const COOKING_STEPS: Array[StringName] = [&"boil", &"simmer", &"steam"]
const UI_COLUMN_X := 560.0

var _recipes: Array[Recipe] = []
var _recipe_index: int = 0
var _pierogi: Cookable
var _in_pot: bool = false
var _last_result: RecipeResult

@onready var _manager: RecipeManager = $RecipeManager
@onready var _scorer: RecipeScorer = $RecipeScorer
@onready var _presenter: RecipePresenter = $RecipePresenter
@onready var _effects: EffectSpawner = $EffectSpawner
@onready var _pot: CookingPot = $CookingPot
@onready var _bowl: FillingBowl = $ScoopableBowl
@onready var _spoon: FillingSpoon = $FillingSpoon
@onready var _flour: FlourPile = $FlourPile
@onready var _dough: Node3D = $DoughSheet
@onready var _label: Label = $Hud/Label
@onready var _hint_bubble: Control = $UiLayer/Ui/HintBubble
@onready var _culture_card: Control = $UiLayer/Ui/CultureCard
@onready var _result_card: Control = $UiLayer/Ui/ResultCard
@onready var _passport_page: Control = $UiLayer/Ui/PassportPage
@onready var _timer_badge: Control = $UiLayer/Ui/TimerBadge


func _ready() -> void:
	# Keep test runs away from the real save file.
	PassportData.persist = false
	PassportData.reset()

	for path in RECIPE_PATHS:
		var recipe := load(path) as Recipe
		recipe.par_time = SANDBOX_PAR_SECONDS
		_recipes.append(recipe)

	_scorer.result_ready.connect(_on_result_ready)
	# Next and Cook again start the dish over, instead of leaving you on an empty screen.
	_presenter.next_pressed.connect(_restart)
	_presenter.again_pressed.connect(_restart)
	_layout_ui()
	_restart()
	_result_card.visible = false
	_culture_card.visible = false


func _process(_delta: float) -> void:
	_label.text = _build_hud_text()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_SPACE:
			_complete_current_step()
		KEY_M:
			_report_example_mistake()
		KEY_R:
			_restart()
		KEY_L:
			_recipe_index = (_recipe_index + 1) % _recipes.size()
			_restart()
		KEY_S:
			_pierogi.sealed = not _pierogi.sealed
		KEY_C:
			_toggle_pierogi_in_pot()
		KEY_H:
			_pot.heated = not _pot.heated
		KEY_UP:
			_pot.water_level += 0.25
		KEY_DOWN:
			_pot.water_level -= 0.25
		KEY_Q:
			_spoon.scoop_from(_bowl)
		KEY_T:
			_tip_spoon()
		KEY_B:
			_bowl.refill()
			_flour.refill()
		KEY_F:
			_use_flour()
		KEY_V:
			_effects.sparkle_at(PIEROGI_REST_POSITION)
		KEY_W:
			_effects.water_drip_at(_dough.global_position + Vector3(0.0, 0.05, 0.0))
		KEY_G:
			_presenter.hints_enabled = not _presenter.hints_enabled
			_restart()
		KEY_P:
			_passport_page.visible = not _passport_page.visible
		KEY_X:
			PassportData.reset()


func _restart() -> void:
	_last_result = null
	_spawn_pierogi()
	_manager.start(_recipes[_recipe_index])


func _spawn_pierogi() -> void:
	if is_instance_valid(_pierogi):
		_pot.remove_cookable(_pierogi)
		_pierogi.queue_free()
	_in_pot = false

	var scene: PackedScene = PIEROGI_SCENE
	if _recipes[_recipe_index].id == &"cepelinai":
		scene = CEPELIN_SCENE
	elif _recipes[_recipe_index].id == &"siomai":
		scene = SIOMAI_SCENE
	_pierogi = scene.instantiate() as Cookable
	add_child(_pierogi)
	_pierogi.position = PIEROGI_REST_POSITION
	_pierogi.burst.connect(_on_pierogi_burst)
	_pierogi.cook_state_changed.connect(_on_pierogi_cook_state_changed)
	_effects.step_anchor = _pierogi


func _toggle_pierogi_in_pot() -> void:
	if _in_pot:
		_pot.remove_cookable(_pierogi)
		_pierogi.position = PIEROGI_REST_POSITION
	else:
		_pierogi.global_position = _pot.global_position + Vector3(0.0, 0.1, 0.0)
		_pot.add_cookable(_pierogi)
	_in_pot = not _in_pot


func _complete_current_step() -> void:
	var step := _manager.current_step()
	if step == null:
		return
	# Serving hands over the finished dish, so a raw or burnt dumpling costs points.
	if step.id == &"serve":
		var reason := _pierogi.get_cook_mistake()
		if reason != &"":
			_manager.report_mistake(reason)
	_manager.complete_step(step.id)


func _report_example_mistake() -> void:
	match _recipes[_recipe_index].id:
		&"cepelinai":
			_manager.report_mistake(&"not_squeezed")
		&"siomai":
			_manager.report_mistake(&"opened")
		_:
			_manager.report_mistake(&"dough_too_thick")


func _tip_spoon() -> void:
	var jitter := Vector3(randf_range(-0.04, 0.04), 0.004, randf_range(-0.04, 0.04))
	_spoon.tip_onto(_dough, _dough.global_position + jitter)


func _use_flour() -> void:
	if _flour.take_portion():
		_effects.flour_puff_at(_dough.global_position + Vector3(0.0, 0.01, 0.0))


func _on_pierogi_burst() -> void:
	_manager.report_mistake(_pierogi.burst_mistake)


func _on_pierogi_cook_state_changed(state: Cookable.CookState) -> void:
	# Ignored unless the current step really is the cooking step.
	if state == Cookable.CookState.COOKED:
		for step_id in COOKING_STEPS:
			_manager.complete_step(step_id)


func _on_result_ready(result: RecipeResult) -> void:
	_last_result = result


## Puts the UI scenes in a column on the right, away from the text on the left.
func _layout_ui() -> void:
	_hint_bubble.scale = Vector2.ONE * 0.8
	_hint_bubble.position = Vector2(UI_COLUMN_X, 10.0)
	_culture_card.scale = Vector2.ONE * 0.6
	_culture_card.position = Vector2(UI_COLUMN_X, 150.0)
	_result_card.scale = Vector2.ONE * 0.7
	_result_card.position = Vector2(UI_COLUMN_X, 150.0)
	_passport_page.scale = Vector2.ONE * 0.5
	_passport_page.position = Vector2(UI_COLUMN_X, 330.0)
	_passport_page.visible = false
	_timer_badge.scale = Vector2.ONE * 0.6
	_timer_badge.position = Vector2(1000.0, 10.0)


func _build_hud_text() -> String:
	var recipe := _manager.recipe
	var lines := PackedStringArray()
	lines.append("%s   %.0fs   hints %s" % [
		recipe.display_name, _manager.elapsed_seconds(), _presenter.hints_enabled
	])
	for i in recipe.step_count():
		var marker := "   "
		if _manager.finished or i < _manager.current_index:
			marker = "[x]"
		elif i == _manager.current_index:
			marker = " > "
		lines.append("%s %s" % [marker, recipe.steps[i].title])

	if is_instance_valid(_pierogi):
		lines.append("")
		lines.append("Dumpling: %s, cook_amount %.2f, sealed %s, burst %s, in pot %s" % [
			Cookable.CookState.keys()[_pierogi.state],
			_pierogi.cook_amount,
			_pierogi.sealed,
			_pierogi.has_burst,
			_in_pot,
		])
	lines.append("Pot: water %.2f, heated %s, boiling %s" % [
		_pot.water_level, _pot.heated, _pot.is_boiling()
	])
	lines.append("Bowl: %.2f   Flour: %.2f   Spoon loaded: %s" % [
		_bowl.amount, _flour.amount, _spoon.loaded
	])

	lines.append("")
	lines.append("Passport: %d star(s) for %s, %d stamp(s)" % [
		PassportData.get_stars(recipe.id), recipe.display_name, PassportData.stamp_count()
	])
	if _last_result != null:
		lines.append("Result: score %d, %d star(s), new stamp %s" % [
			_last_result.score, _last_result.stars, _last_result.new_stamp
		])
		lines.append("Mistakes: %s" % [_last_result.mistakes])

	lines.append("")
	lines.append("SPACE step  M mistake  R restart  L recipe  S seal  C pot in/out  H heat")
	lines.append("UP/DOWN water  Q scoop  T tip  B refill  F flour  V sparkle  W drip")
	lines.append("G hints  P passport  X wipe passport")
	return "\n".join(lines)
