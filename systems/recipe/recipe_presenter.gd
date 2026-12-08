class_name RecipePresenter
extends Node
## Connects a recipe run to the UI scenes in scenes/ui/, so the UI never needs to know
## about recipes. It does four things:
##
##   hint bubble   shows each step's hint, and the guide's message after a mistake
##   culture card  pops up when a step that has a culture card is completed
##   result card   fills in title, tip and stars when the recipe is scored
##   passport      thumps the right stamp down when a dish earns its stamp for the
##                 first time, and shows the stamps already earned
##
## Every UI reference is optional, so a scene can use only the parts it has. Each UI
## path can point at a plain Control, or at an XR Tools Viewport2Din3D panel: then the
## presenter uses the UI scene inside the panel (this is how the UI shows in VR).

## The player pressed Next on the result card.
signal next_pressed
## The player pressed "Cook again" on the result card.
signal again_pressed
## The player pressed the passport button.
signal passport_pressed

## The hint text never gets narrower than this, so it cannot be squashed to nothing.
const HINT_LABEL_MIN_WIDTH := 380.0
const TIMER_LATE_COLOR := Color(0.85, 0.2, 0.2)

@export_group("Links (paths to nodes)")
@export var manager_path: NodePath
@export var scorer_path: NodePath
@export var hint_bubble_path: NodePath
@export var culture_card_path: NodePath
@export var result_card_path: NodePath
@export var passport_page_path: NodePath
## The small "Passport" button panel (scenes/ui/passport_button.tscn). Optional.
@export var passport_button_path: NodePath
## The challenge-mode timer (scenes/ui/timer_badge.tscn). Optional. It only shows while
## hints are off, counts up from the start of the dish, and turns red once the dish
## takes longer than the recipe's par time.
@export var timer_badge_path: NodePath
@export_group("")
## Turn off for challenge mode: hints stay hidden (mistake messages still show).
## With use_game_flow on, this follows the Hints switch in the passport book.
@export var hints_enabled: bool = true
## Put "Step 3 of 7 · " in front of every hint.
@export var show_step_numbers: bool = true
## Let the buttons move between scenes through the GameFlow autoload: Next goes to
## the passport, "Cook again" reloads the kitchen, the passport button goes to the
## passport. Turn off in test scenes that should stay where they are.
@export var use_game_flow: bool = true
## How long a mistake message stays before the step's hint comes back.
@export var mistake_seconds: float = 4.0
## How long a culture card stays on screen.
@export var culture_seconds: float = 12.0
## Which passport stamp belongs to which recipe: stamp node name -> recipe id.
@export var stamp_recipes: Dictionary = {
	"StampPoland": "pierogi_ruskie",
	"StampLithuania": "cepelinai",
	"StampPhilippines": "siomai",
}

var manager: RecipeManager
var scorer: RecipeScorer
var hint_bubble: Control
var culture_card: Control
var result_card: Control
var passport_page: Control
var passport_button: Control
var timer_badge: Control

var _hint_token: int = 0
var _culture_token: int = 0
var _timer_late: bool = false


func _ready() -> void:
	manager = _resolve(manager_path) as RecipeManager
	scorer = _resolve(scorer_path) as RecipeScorer
	if use_game_flow:
		hints_enabled = GameFlow.hints_enabled
	if manager == null:
		push_warning("RecipePresenter: no RecipeManager found. Set manager_path.")

	if manager != null:
		manager.recipe_started.connect(_on_recipe_started)
		manager.step_started.connect(_on_step_started)
		manager.step_completed.connect(_on_step_completed)
		manager.mistake_made.connect(_on_mistake_made)
	if scorer != null:
		scorer.result_ready.connect(_on_result_ready)
	PassportData.stamp_earned.connect(_on_stamp_earned)
	PassportData.passport_changed.connect(_sync_passport_page)

	_resolve_ui()
	if _ui_missing():
		# A VR panel creates its UI scene a moment after it enters the tree.
		await get_tree().process_frame
		_resolve_ui()
	_setup_ui()


func _process(_delta: float) -> void:
	_update_timer()


func _resolve_ui() -> void:
	hint_bubble = _resolve_control(hint_bubble_path)
	culture_card = _resolve_control(culture_card_path)
	result_card = _resolve_control(result_card_path)
	passport_page = _resolve_control(passport_page_path)
	passport_button = _resolve_control(passport_button_path)
	timer_badge = _resolve_control(timer_badge_path)


func _ui_missing() -> bool:
	return (
		(not hint_bubble_path.is_empty() and hint_bubble == null)
		or (not culture_card_path.is_empty() and culture_card == null)
		or (not result_card_path.is_empty() and result_card == null)
		or (not passport_page_path.is_empty() and passport_page == null)
		or (not passport_button_path.is_empty() and passport_button == null)
		or (not timer_badge_path.is_empty() and timer_badge == null)
	)


func _setup_ui() -> void:
	_set_visible(culture_card, false)
	_set_visible(result_card, false)
	var next_button := _find(result_card, "VBox/NextButton") as Button
	if next_button != null and not next_button.pressed.is_connected(_on_next_button_pressed):
		next_button.pressed.connect(_on_next_button_pressed)
	var again_button := _find(result_card, "VBox/AgainButton") as Button
	if again_button != null and not again_button.pressed.is_connected(_on_again_button_pressed):
		again_button.pressed.connect(_on_again_button_pressed)
	var passport_btn := _find(passport_button, "PassportButton") as Button
	if passport_btn != null and not passport_btn.pressed.is_connected(_on_passport_button_pressed):
		passport_btn.pressed.connect(_on_passport_button_pressed)
	_sync_passport_page()
	_show_current_hint()


## A plain Control, or the UI scene inside an XR Tools Viewport2Din3D panel.
func _resolve_control(path: NodePath) -> Control:
	var node := _resolve(path)
	if node == null:
		return null
	if node.has_method("get_scene_instance"):
		return node.call("get_scene_instance") as Control
	return node as Control


## Challenge mode (hints off): shows the time since the dish started, red once it is
## over the recipe's par time. The time stops when the dish is finished.
func _update_timer() -> void:
	if timer_badge == null or manager == null or manager.recipe == null:
		return
	var show_timer := not hints_enabled and (manager.running or manager.finished)
	timer_badge.visible = show_timer
	if not show_timer:
		return
	var label := _find(timer_badge, "Time") as Label
	if label == null:
		return
	var elapsed := manager.elapsed_seconds()
	var whole := int(elapsed)
	label.text = "%d:%02d" % [floori(whole / 60.0), whole % 60]
	var late := elapsed > manager.recipe.par_time
	if late != _timer_late:
		_timer_late = late
		if late:
			label.add_theme_color_override("font_color", TIMER_LATE_COLOR)
		else:
			label.remove_theme_color_override("font_color")


## Shows a message in the hint bubble for mistake_seconds, then brings the hint back.
func say(message: String) -> void:
	_show_hint(message)
	_hint_token += 1
	var token := _hint_token
	await get_tree().create_timer(mistake_seconds).timeout
	if token == _hint_token:
		_show_current_hint()


func _show_current_hint() -> void:
	var step: RecipeStep = null
	if manager != null:
		step = manager.current_step()
	if step == null or not hints_enabled:
		_set_visible(hint_bubble, false)
		return
	var text := step.hint
	if show_step_numbers and manager.recipe != null:
		text = "Step %d of %d · %s" % [
			manager.current_index + 1, manager.recipe.step_count(), step.hint
		]
	_show_hint(text)


func _show_hint(text: String) -> void:
	print("[hint] shown=%s hints_enabled=%s text=%s" % [text != "", hints_enabled, text])
	var label := _find(hint_bubble, "HBox/Text") as Label
	if label != null:
		label.text = text
		label.custom_minimum_size.x = HINT_LABEL_MIN_WIDTH
	_set_visible(hint_bubble, text != "")
	_shrink_to_fit(hint_bubble)


func _show_culture_card(step: RecipeStep) -> void:
	var title := _find(culture_card, "VBox/Title") as Label
	var body := _find(culture_card, "VBox/Body") as Label
	var word := _find(culture_card, "VBox/Word") as Label
	if title == null:
		return
	title.text = step.culture_title
	if body != null:
		body.text = step.culture_body
	if word != null:
		word.text = step.culture_word
	_set_visible(culture_card, true)
	_shrink_to_fit(culture_card)

	_culture_token += 1
	var token := _culture_token
	await get_tree().create_timer(culture_seconds).timeout
	if token == _culture_token:
		_set_visible(culture_card, false)


## Stamps shown as earned for every recipe that has one, with no animation.
func _sync_passport_page() -> void:
	if passport_page == null:
		return
	for stamp_name in stamp_recipes:
		var stamp := passport_page.find_child(String(stamp_name), true, false)
		if stamp == null:
			continue
		var recipe_id := StringName(String(stamp_recipes[stamp_name]))
		if PassportData.has_stamp(recipe_id) and not stamp.get("stamped"):
			stamp.set("stamped", true)
		elif not PassportData.has_stamp(recipe_id) and stamp.get("stamped"):
			stamp.set("stamped", false)


func _on_stamp_earned(recipe_id: StringName, _stars: int) -> void:
	if passport_page == null:
		return
	for stamp_name in stamp_recipes:
		if String(stamp_recipes[stamp_name]) != String(recipe_id):
			continue
		var stamp := passport_page.find_child(String(stamp_name), true, false)
		if stamp != null and stamp.has_method("stamp"):
			stamp.call("stamp")


func _on_recipe_started(_recipe: Recipe) -> void:
	_set_visible(result_card, false)
	_set_visible(culture_card, false)


func _on_step_started(_index: int, _step: RecipeStep) -> void:
	_hint_token += 1
	_show_current_hint()


func _on_step_completed(_index: int, step: RecipeStep) -> void:
	if step.culture_title != "":
		_show_culture_card(step)


func _on_mistake_made(reason: StringName, _step: RecipeStep) -> void:
	var message := manager.recipe.get_mistake_message(reason)
	if message != "":
		say(message)


func _on_result_ready(result: RecipeResult) -> void:
	var recipe := manager.recipe
	var title := _find(result_card, "VBox/Title") as Label
	var tip := _find(result_card, "VBox/Tip") as Label
	var stars := _find(result_card, "VBox/star_score")
	if title != null:
		title.text = "%s done!" % recipe.display_name
	if tip != null:
		tip.text = recipe.get_tip(result.stars)
	_set_visible(hint_bubble, false)
	_set_visible(culture_card, false)
	_hint_token += 1
	_culture_token += 1
	_set_visible(result_card, true)
	_shrink_to_fit(result_card)
	if stars != null and stars.has_method("show_stars"):
		stars.call("show_stars", result.stars)


func _on_next_button_pressed() -> void:
	_set_visible(result_card, false)
	next_pressed.emit()
	if use_game_flow:
		GameFlow.go_to_passport(1)


func _on_again_button_pressed() -> void:
	_set_visible(result_card, false)
	again_pressed.emit()
	if use_game_flow:
		GameFlow.restart_kitchen()


func _on_passport_button_pressed() -> void:
	passport_pressed.emit()
	if use_game_flow:
		GameFlow.go_to_passport(1)


## A Control grows to fit its text but never shrinks back by itself. After the text
## changes, wait for the layout to settle, then reset the card to its smallest size.
func _shrink_to_fit(control: Control) -> void:
	if control == null:
		return
	for _i in 2:
		await get_tree().process_frame
		control.size = Vector2(control.custom_minimum_size.x, 0.0)


func _resolve(path: NodePath) -> Node:
	if path.is_empty():
		return null
	return get_node_or_null(path)


func _find(root: Node, path: String) -> Node:
	if root == null:
		return null
	return root.get_node_or_null(path)


func _set_visible(control: Control, value: bool) -> void:
	if control != null:
		control.visible = value
