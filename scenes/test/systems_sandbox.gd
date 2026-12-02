extends Node3D
## Keyboard test bench for the game systems. No headset needed: open this scene and press F6.
##
##   SPACE  finish the current recipe step      M  report a mistake
##   R      restart recipe + new pierogi        S  seal / unseal the pierogi
##   C      put the pierogi in / out of the pot H  heat the pot on / off
##   UP     more water                          DOWN  less water
##   Q      scoop filling with the spoon        T  tip the spoon onto the dough
##   B      refill the bowl                     X  wipe the passport
##
## Try: press S so the pierogi is sealed, C to drop it in, wait for it to turn golden
## (the "boil" step completes by itself), C to take it out, then walk through the rest
## with SPACE. Leave it unsealed to see it burst, or leave it in too long to burn it.

const PIEROGI_SCENE := preload("res://scenes/systems/cookable_pierogi.tscn")
const PIEROGI_REST_POSITION := Vector3(0.1, 0.75, 0.0)
const MISTAKE_REASON := &"dough_too_dry"

var _pierogi: Cookable
var _in_pot: bool = false
var _last_result: RecipeResult

@onready var _manager: RecipeManager = $RecipeManager
@onready var _scorer: RecipeScorer = $RecipeScorer
@onready var _pot: CookingPot = $CookingPot
@onready var _bowl: FillingBowl = $ScoopableBowl
@onready var _spoon: FillingSpoon = $FillingSpoon
@onready var _dough: Node3D = $DoughSheet
@onready var _label: Label = $Hud/Label


func _ready() -> void:
	# Keep test runs away from the real save file.
	PassportData.persist = false
	PassportData.reset()

	_scorer.result_ready.connect(_on_result_ready)
	_restart()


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
			_manager.report_mistake(MISTAKE_REASON)
		KEY_R:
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
		KEY_X:
			PassportData.reset()


func _restart() -> void:
	_last_result = null
	_spawn_pierogi()
	_manager.start()


func _spawn_pierogi() -> void:
	if is_instance_valid(_pierogi):
		_pot.remove_cookable(_pierogi)
		_pierogi.queue_free()
	_in_pot = false

	_pierogi = PIEROGI_SCENE.instantiate() as Cookable
	add_child(_pierogi)
	_pierogi.position = PIEROGI_REST_POSITION
	_pierogi.burst.connect(_on_pierogi_burst)
	_pierogi.cook_state_changed.connect(_on_pierogi_cook_state_changed)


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
	# Serving hands over the finished dish, so a raw or burnt pierogi costs points.
	if step.id == &"serve":
		var reason := _pierogi.get_cook_mistake()
		if reason != &"":
			_manager.report_mistake(reason)
	_manager.complete_step(step.id)


func _tip_spoon() -> void:
	var jitter := Vector3(randf_range(-0.04, 0.04), 0.004, randf_range(-0.04, 0.04))
	_spoon.tip_onto(_dough, _dough.global_position + jitter)


func _on_pierogi_burst() -> void:
	_manager.report_mistake(&"burst")


func _on_pierogi_cook_state_changed(state: Cookable.CookState) -> void:
	# Ignored unless the current step really is "boil".
	if state == Cookable.CookState.COOKED:
		_manager.complete_step(&"boil")


func _on_result_ready(result: RecipeResult) -> void:
	_last_result = result


func _build_hud_text() -> String:
	var recipe := _manager.recipe
	var lines := PackedStringArray()
	lines.append("%s   %.0fs" % [recipe.display_name, _manager.elapsed_seconds()])
	for i in recipe.step_count():
		var marker := "   "
		if _manager.finished or i < _manager.current_index:
			marker = "[x]"
		elif i == _manager.current_index:
			marker = " > "
		lines.append("%s %s" % [marker, recipe.steps[i].title])

	var step := _manager.current_step()
	if step != null:
		lines.append("")
		lines.append("Hint: %s" % step.hint)

	if is_instance_valid(_pierogi):
		lines.append("")
		lines.append("Pierogi: %s, cook_amount %.2f, sealed %s, burst %s, in pot %s" % [
			Cookable.CookState.keys()[_pierogi.state],
			_pierogi.cook_amount,
			_pierogi.sealed,
			_pierogi.has_burst,
			_in_pot,
		])
	lines.append("Pot: water %.2f, heated %s, boiling %s" % [
		_pot.water_level, _pot.heated, _pot.is_boiling()
	])
	lines.append("Bowl: %.2f full   Spoon loaded: %s" % [_bowl.amount, _spoon.loaded])

	lines.append("")
	lines.append("Passport: %d stars for %s, %d stamp(s)" % [
		PassportData.get_stars(recipe.id), recipe.display_name, PassportData.stamp_count()
	])
	if _last_result != null:
		lines.append("Result: score %d, %d star(s), new stamp %s, mistakes %s" % [
			_last_result.score, _last_result.stars, _last_result.new_stamp, _last_result.mistakes
		])

	lines.append("")
	lines.append("SPACE step  M mistake  R restart  S seal  C pot in/out  H heat")
	lines.append("UP/DOWN water  Q scoop  T tip  B refill bowl  X wipe passport")
	return "\n".join(lines)
