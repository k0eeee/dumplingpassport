extends Node3D
## The first scene of the game: the passport book floats in front of the player.
## The Visit buttons open the kitchens (through the GameFlow autoload) and the
## Hints switch turns learn mode on and off.
##
## The VR rig in this scene is a copy of the one in poland_kitchen.tscn, so the
## pointer and hands behave the same way.
##
## No headset? Press 1, 2 or 3 to visit Poland, Lithuania or the Philippines, and
## Escape inside a kitchen to come back here.

## How long the "coming soon" notice stays on screen.
const NOTICE_SECONDS := 3.0
const HINTS_TOGGLE_PATH := "VBox/Nav/HintsToggle"

@export var book_panel_path: NodePath
@export var notice_path: NodePath
## The Quest's own pointing ray (it works with hands and with controllers, and is the one
## that is comfortable for the wrist). The older pinch-gesture ray is off unless this is false.
@export var use_system_ray := true

var _book: Control
var _notice: Label3D
var _notice_token: int = 0


func _ready() -> void:
	_notice = get_node_or_null(notice_path) as Label3D
	GameFlow.kitchen_missing.connect(_on_kitchen_missing)
	if use_system_ray:
		var hand_pointer := get_node_or_null("XROrigin3D/HandPointer")
		if hand_pointer != null:
			hand_pointer.queue_free()
	_tint_pointers()

	# A VR panel creates its UI scene a moment after it enters the tree.
	var panel := get_node_or_null(book_panel_path)
	for _i in 4:
		if panel != null and panel.has_method("get_scene_instance"):
			_book = panel.call("get_scene_instance") as Control
		if _book != null:
			break
		await get_tree().process_frame
	if _book == null:
		push_warning("StartScreen: could not find the passport book. Check book_panel_path.")
		return

	_book.connect("visit_requested", _on_visit_requested)
	_book.connect("hints_toggled", _on_hints_toggled)
	var toggle := _book.get_node_or_null(HINTS_TOGGLE_PATH) as CheckButton
	if toggle != null:
		toggle.set_pressed_no_signal(GameFlow.hints_enabled)
	_book.call("show_page", GameFlow.start_page)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_1:
			GameFlow.go_to_kitchen(&"pierogi_ruskie")
		KEY_2:
			GameFlow.go_to_kitchen(&"cepelinai")
		KEY_3:
			GameFlow.go_to_kitchen(&"siomai")


func _on_visit_requested(recipe_id: StringName) -> void:
	GameFlow.go_to_kitchen(recipe_id)


func _on_hints_toggled(enabled: bool) -> void:
	GameFlow.hints_enabled = enabled


func _on_kitchen_missing(recipe_id: StringName) -> void:
	_say("This kitchen isn't built yet – coming soon! (%s)" % recipe_id)


func _say(message: String) -> void:
	if _notice == null:
		return
	_notice.text = message
	_notice_token += 1
	var token := _notice_token
	await get_tree().create_timer(NOTICE_SECONDS).timeout
	if token == _notice_token:
		_notice.text = ""


## TEMPORARY test aid: the hand pointer's laser is orange and the controller pointer's is
## cyan, and each one prints a line to the log when it presses something, so we can tell
## which of the two lines in the headset is which.
func _tint_pointers() -> void:
	_tint_pointer("XROrigin3D/HandPointer/FunctionPointer", Color(1.0, 0.5, 0.1), "hand")
	_tint_pointer("XROrigin3D/ControllerPointer/FunctionPointer", Color(0.2, 0.8, 1.0), "controller")


func _tint_pointer(path: String, color: Color, label: String) -> void:
	var pointer := get_node_or_null(path)
	if pointer == null:
		return
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pointer.set("laser_material", material)
	pointer.set("laser_hit_material", material)
	pointer.connect("pointing_event", func(event) -> void:
		if event.event_type == XRToolsPointerEvent.Type.PRESSED:
			print("[pointer] %s pointer pressed" % label)
	)
