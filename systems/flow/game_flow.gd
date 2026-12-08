extends Node
## Moves the player between the start screen (the passport book) and the kitchens,
## and remembers the settings that must survive a scene change.
##
## It is an autoload, so any script can call it:
##   GameFlow.go_to_kitchen(&"cepelinai")   # open a kitchen by recipe id
##   GameFlow.go_to_passport()              # back to the start screen
##   GameFlow.restart_kitchen()             # cook the same dish again
##
## Without a headset, Escape in a kitchen goes back to the passport (the passport button
## needs the VR pointer).
##
## Add a kitchen by putting its scene in KITCHEN_SCENES. A kitchen whose scene file does
## not exist yet is skipped with the kitchen_missing signal, so the start screen can say
## "coming soon" instead of crashing.

## A Visit button was pressed for a kitchen that has no scene yet.
signal kitchen_missing(recipe_id: StringName)
## The Hints switch in the passport changed.
signal hints_changed(enabled: bool)

const START_SCENE := "res://scenes/start/start_screen.tscn"
const KITCHEN_SCENES := {
	&"pierogi_ruskie": "res://scenes/kitchens/poland_kitchen.tscn",
	&"cepelinai": "res://scenes/kitchens/lithuania_kitchen.tscn",
	&"siomai": "res://scenes/kitchens/philippines_kitchen.tscn",
}

## Where the player's head should end up in a kitchen (world metres, x/z only). The tables sit
## at z = -0.6 and reach z = -0.2, so standing at z = 0.45 puts them about 65 cm away.
const KITCHEN_STAND_POSITION := Vector3(0.0, 0.0, 0.45)

## How far the whole kitchen is raised relative to the player, in metres. Raise it if the table
## feels too low (the headset's floor can sit lower than you expect, for example when seated).
const KITCHEN_TABLE_RAISE := 0.15

## The headset pose can arrive late or jump when a scene starts, so the player is placed again
## every frame for this many seconds. Head movement is cancelled meanwhile, so keep it short.
const PLACE_SECONDS := 0.6

## The pointing ray used on the start screen, added to the kitchens too (they ship the older one).
const CONTROLLER_POINTER := preload("res://scenes/xr/controller_pointer.tscn")

## Learn mode (true) shows step hints; challenge mode (false) hides them.
var hints_enabled: bool = true: set = set_hints_enabled
## Which passport page the start screen opens on: 0 cover, 1 stamps, 2 culture cards.
var start_page: int = 0
## The recipe id of the kitchen the player is in, or empty on the start screen.
var current_recipe_id: StringName = &""


var _recenter_connected := false


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or key.keycode != KEY_ESCAPE:
		return
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		go_to_passport(1)


func has_kitchen(recipe_id: StringName) -> bool:
	return KITCHEN_SCENES.has(recipe_id) and ResourceLoader.exists(KITCHEN_SCENES[recipe_id])


## Opens the kitchen for this recipe. Returns false if that kitchen is not built yet.
func go_to_kitchen(recipe_id: StringName) -> bool:
	if not has_kitchen(recipe_id):
		push_warning("GameFlow: no kitchen scene for '%s' yet." % recipe_id)
		kitchen_missing.emit(recipe_id)
		return false
	current_recipe_id = recipe_id
	get_tree().change_scene_to_file(KITCHEN_SCENES[recipe_id])
	return true


## Goes back to the passport. page: 0 cover, 1 stamps, 2 culture cards.
func go_to_passport(page: int = 1) -> void:
	start_page = page
	current_recipe_id = &""
	get_tree().change_scene_to_file(START_SCENE)


## Reloads the current kitchen so the dish can be cooked again.
func restart_kitchen() -> void:
	get_tree().reload_current_scene()


func set_hints_enabled(value: bool) -> void:
	if value == hints_enabled:
		return
	hints_enabled = value
	hints_changed.emit(value)


## A new XROrigin3D appeared (a scene just loaded). In a kitchen, stand the player at the table.
func _on_node_added(node: Node) -> void:
	if node is XROrigin3D:
		_place_player_in_kitchen.call_deferred(node)


func _place_player_in_kitchen(origin: XROrigin3D) -> void:
	var elapsed := 0.0
	var first := true
	while elapsed < PLACE_SECONDS:
		await get_tree().process_frame
		if not is_instance_valid(origin) or not origin.is_inside_tree():
			return
		var scene := get_tree().current_scene
		if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
			return
		_move_player_to_stand(origin)
		if first:
			first = false
			_install_pointer(origin)
			var cam := origin.get_node_or_null("XRCamera3D") as XRCamera3D
			print("[stand] head local %s, origin now %s" % [cam.position, origin.position])
		elapsed += get_process_delta_time()
	var xr := XRServer.get_primary_interface()
	if xr != null and not _recenter_connected:
		_recenter_connected = true
		# The Meta button recentre puts the head back near the origin, so stand there again.
		xr.pose_recentered.connect(_on_pose_recentered)


func _on_pose_recentered() -> void:
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		return
	var origin := scene.get_node_or_null("XROrigin3D") as XROrigin3D
	if origin != null:
		_move_player_to_stand(origin)


## Turns and moves the XR origin so the player's head is at KITCHEN_STAND_POSITION,
## looking towards -Z (at the table), and lowers the origin by KITCHEN_TABLE_RAISE.
func _move_player_to_stand(origin: XROrigin3D) -> void:
	var camera := origin.get_node_or_null("XRCamera3D") as XRCamera3D
	if camera == null:
		return
	var head_yaw := camera.transform.basis.get_euler(EULER_ORDER_YXZ).y
	origin.basis = Basis(Vector3.UP, -head_yaw)
	var head_offset := origin.basis * Vector3(camera.position.x, 0.0, camera.position.z)
	origin.position = Vector3(KITCHEN_STAND_POSITION.x, -KITCHEN_TABLE_RAISE, KITCHEN_STAND_POSITION.z)
	origin.position -= head_offset


## The kitchen scenes still have the old grip-pose pointer, which cannot click. Swap it for the
## working one here until the kitchens carry their own (a kitchen that has one is left alone).
func _install_pointer(origin: XROrigin3D) -> void:
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		return
	if origin.get_node_or_null("ControllerPointer") != null:
		return
	var old_pointer := origin.get_node_or_null("right_controller/FunctionPointer")
	if old_pointer != null:
		old_pointer.queue_free()
	origin.add_child(CONTROLLER_POINTER.instantiate())
