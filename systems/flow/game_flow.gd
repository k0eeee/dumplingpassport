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
## The table height or distance was changed in the settings panel.
signal calibration_changed

const START_SCENE := "res://scenes/start/start_screen.tscn"
const KITCHEN_SCENES := {
	&"pierogi_ruskie": "res://scenes/kitchens/poland_kitchen.tscn",
	&"cepelinai": "res://scenes/kitchens/lithuania_kitchen.tscn",
	&"siomai": "res://scenes/kitchens/philippines_kitchen.tscn",
	&"final_table": "res://scenes/kitchens/final_table.tscn",
}

## How long a fist must be held before it counts as a grab, in seconds.
const GRIP_HOLD_SECONDS := 0.1

## How long the hand must stop looking like a fist before the grab lets go, in seconds.
const GRIP_RELEASE_SECONDS := 0.25

## How far back from the origin the player's head is put in a kitchen, in metres. The tables
## reach z = -0.2, so 0.45 puts the near edge about 65 cm away. Changeable in the settings panel.
const DEFAULT_STAND_DISTANCE := 0.45

## How far the whole kitchen is raised relative to the player, in metres. Raise it if the table
## feels too low (the headset's floor can sit lower than you expect, for example when seated).
const DEFAULT_TABLE_RAISE := 0.15

## Limits for the two settings, so the table cannot be nudged out of reach.
const MIN_TABLE_RAISE := -0.2
const MAX_TABLE_RAISE := 0.6
const MIN_STAND_DISTANCE := 0.2
const MAX_STAND_DISTANCE := 1.0

const SETTINGS_PATH := "user://settings.cfg"

## The headset pose can arrive late or jump when a scene starts, so the player is placed again
## every frame for this many seconds. Head movement is cancelled meanwhile, so keep it short.
const PLACE_SECONDS := 0.6

## Picks things up with Touch controllers (the hand setup in the kitchens only works for hands).
const FUNCTION_PICKUP := preload("res://addons/godot-xr-tools/functions/function_pickup.tscn")

## Gives a controller a "gesture" (Fist or Index Pinch) from its buttons, like a hand has.
const CONTROLLER_GESTURE := preload("res://systems/flow/controller_gesture.gd")

## How often to check whether Touch controllers or hands are being used, in seconds.
const CONTROLLER_CHECK_SECONDS := 0.5

## Size of the ball that shows where a controller is, in metres.
const CONTROLLER_BALL_RADIUS := 0.03

## The pointing ray used on the start screen, added to the kitchens too (they ship the older one).
const CONTROLLER_POINTER := preload("res://scenes/xr/controller_pointer.tscn")

## Learn mode (true) shows step hints; challenge mode (false) hides them.
var hints_enabled: bool = true: set = set_hints_enabled
## Which passport page the start screen opens on: 0 cover, 1 stamps, 2 culture cards.
var start_page: int = 0
## The recipe id of the kitchen the player is in, or empty on the start screen.
var current_recipe_id: StringName = &""
## Table height setting: how far the kitchen is raised relative to the player, in metres.
var table_raise: float = DEFAULT_TABLE_RAISE
## Distance setting: how far back from the origin the player's head is placed, in metres.
var stand_distance: float = DEFAULT_STAND_DISTANCE


var _recenter_connected := false
var _last_controllers_wanted := false


func _ready() -> void:
	_load_settings()
	get_tree().node_added.connect(_on_node_added)
	var timer := Timer.new()
	timer.wait_time = CONTROLLER_CHECK_SECONDS
	timer.autostart = true
	timer.timeout.connect(_check_controllers)
	add_child(timer)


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


## Moves the table up (positive) or down (negative) relative to the player, in metres.
func nudge_table_height(delta: float) -> void:
	table_raise = clampf(table_raise + delta, MIN_TABLE_RAISE, MAX_TABLE_RAISE)
	_calibration_updated()


## Moves the player further from (positive) or closer to (negative) the table, in metres.
func nudge_stand_distance(delta: float) -> void:
	stand_distance = clampf(stand_distance + delta, MIN_STAND_DISTANCE, MAX_STAND_DISTANCE)
	_calibration_updated()


func reset_calibration() -> void:
	table_raise = DEFAULT_TABLE_RAISE
	stand_distance = DEFAULT_STAND_DISTANCE
	_calibration_updated()


func _calibration_updated() -> void:
	_save_settings()
	calibration_changed.emit()
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		return
	var origin := scene.get_node_or_null("XROrigin3D") as XROrigin3D
	if origin != null:
		_move_player_to_stand(origin, true)


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	table_raise = clampf(
		float(config.get_value("calibration", "table_raise", DEFAULT_TABLE_RAISE)),
		MIN_TABLE_RAISE, MAX_TABLE_RAISE)
	stand_distance = clampf(
		float(config.get_value("calibration", "stand_distance", DEFAULT_STAND_DISTANCE)),
		MIN_STAND_DISTANCE, MAX_STAND_DISTANCE)


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("calibration", "table_raise", table_raise)
	config.set_value("calibration", "stand_distance", stand_distance)
	config.save(SETTINGS_PATH)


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
		if first:
			_reconnect_hand_detectors(origin)
		var scene := get_tree().current_scene
		if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
			return
		_move_player_to_stand(origin)
		if first:
			first = false
			_install_pointer(origin)
			_log_grab_debug(origin)
			var cam := origin.get_node_or_null("XRCamera3D") as XRCamera3D
			print("[stand] head local %s, origin now %s" % [cam.position, origin.position])
		elapsed += get_process_delta_time()
	var xr := XRServer.get_primary_interface()
	if xr != null and not _recenter_connected:
		_recenter_connected = true
		# The Meta button recentre puts the head back near the origin, so stand there again.
		xr.pose_recentered.connect(_on_pose_recentered)


## Stops things being dropped while the hand is still closed. The hand-to-controller part only
## needs the poses that make a button press (the fist that makes "grip"), but it was checking
## every pose in the set, so a closed hand that looked a bit like a thumbs up or a point lost
## the grip. It now only looks for its own poses, starts a little sooner and lets go slower.
func _make_grip_steady(controller: HandPoseController) -> void:
	if controller.has_meta(&"grip_steady") or controller.controller_action_map == null:
		return
	controller.set_meta(&"grip_steady", true)
	var steady := HandPoseSet.new()
	for action in controller.controller_action_map.actions:
		var pose := action.pose.duplicate() as HandPose  # the fist is shared, so copy it
		pose.hold_time = GRIP_HOLD_SECONDS
		pose.release_time = GRIP_RELEASE_SECONDS
		steady.poses.append(pose)
	controller.hand_pose_set = steady
	print("[hands] %s only looks for %d pose(s)" % [controller.controller_tracker_name,
			steady.poses.size()])


func _on_pose_recentered() -> void:
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		return
	var origin := scene.get_node_or_null("XROrigin3D") as XROrigin3D
	if origin != null:
		_move_player_to_stand(origin)


## Turns and moves the XR origin so the player's head is stand_distance behind the origin,
## looking towards -Z (at the table), and lowers the origin by table_raise. With keep_facing the
## turn is left alone, so changing a setting does not swing the room round to where you look.
func _move_player_to_stand(origin: XROrigin3D, keep_facing: bool = false) -> void:
	var camera := origin.get_node_or_null("XRCamera3D") as XRCamera3D
	if camera == null:
		return
	if not keep_facing:
		var head_yaw := camera.transform.basis.get_euler(EULER_ORDER_YXZ).y
		origin.basis = Basis(Vector3.UP, -head_yaw)
	var head_offset := origin.basis * Vector3(camera.position.x, 0.0, camera.position.z)
	origin.position = Vector3(0.0, -table_raise, stand_distance) - head_offset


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


## TEMPORARY test aid for the grabbing problem: shows each hand's detected pose on the hand,
## and prints a line to the log whenever a grip is pressed or released, or something is picked
## up or dropped.
func _log_grab_debug(origin: XROrigin3D) -> void:
	for side in ["left", "right"]:
		var label := origin.get_node_or_null("%s/label" % side) as Node3D
		if label != null:
			label.visible = true
		var controller := origin.get_node_or_null("%s_controller" % side) as XRController3D
		if controller == null:
			continue
		controller.button_pressed.connect(
			func(action: String) -> void: print("[grab] %s pressed %s" % [side, action]))
		controller.button_released.connect(
			func(action: String) -> void: print("[grab] %s released %s" % [side, action]))
		var pickup := controller.get_node_or_null("FunctionPickup")
		if pickup != null and pickup.has_signal("has_picked_up"):
			pickup.connect("has_picked_up", func(what: Node) -> void:
				print("[grab] %s picked up %s" % [side, what.name]))
			pickup.connect("has_dropped", func() -> void: print("[grab] %s dropped" % side))


## The Hand Pose Detector addon only looks up its hand tracker when the headset announces one.
## That announcement happens once, at the start of the app, so a detector in a scene we switch
## to never hears it and stays blind: no fist, no pinch, no grabbing. Look the tracker up here.
func _reconnect_hand_detectors(node: Node) -> void:
	var controller := node as HandPoseController
	if controller != null:
		_make_grip_steady(controller)
	var detector := node as HandPoseDetector
	if detector != null and detector.hand_tracker == null:
		detector.hand_tracker = XRServer.get_tracker(detector.hand_tracker_name) as XRHandTracker
		print("[hands] %s tracker %s" % [detector.hand_tracker_name, detector.hand_tracker])
	for child in node.get_children():
		_reconnect_hand_detectors(child)


## True when the player is holding Touch controllers rather than using tracked hands. Hands
## always win: while the headset is tracking either hand, this is false.
func _controllers_active() -> bool:
	for side in ["left", "right"]:
		var hand := XRServer.get_tracker("/user/hand_tracker/%s" % side) as XRHandTracker
		# With controllers in hand the headset still reports hands that follow the controllers,
		# so only real hand tracking counts here.
		if (hand != null and hand.has_tracking_data
				and hand.hand_tracking_source != XRHandTracker.HAND_TRACKING_SOURCE_CONTROLLER):
			return false
	var tracker := XRServer.get_tracker(&"right_hand") as XRPositionalTracker
	if tracker == null:
		return false
	var profile := tracker.profile
	return profile != "" and not profile.contains("hand")


## Adds grabbing for Touch controllers in a kitchen, and takes it away again when the player
## goes back to hands, so the two kinds of grabbing never fight over the same object.
func _check_controllers() -> void:
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		return
	var origin := scene.get_node_or_null("XROrigin3D") as XROrigin3D
	if origin == null:
		return
	var wanted := _controllers_active()
	if wanted != _last_controllers_wanted:
		_last_controllers_wanted = wanted
		print("[controllers] controllers wanted: %s (profile %s)" % [wanted, _right_profile()])
	for side in ["left", "right"]:
		var node_name := "ControllerPickup_%s" % side
		var existing := origin.get_node_or_null(node_name)
		if wanted and existing == null:
			origin.add_child(_make_controller_pickup(side, node_name))
		elif not wanted and existing != null:
			existing.queue_free()


func _make_controller_pickup(side: String, node_name: String) -> XRController3D:
	var controller := XRController3D.new()
	controller.set_script(CONTROLLER_GESTURE)  # grip = Fist, trigger = Index Pinch
	controller.name = node_name
	controller.tracker = StringName("%s_hand" % side)
	controller.pose = &"grip"
	controller.show_when_tracked = true

	var pickup := FUNCTION_PICKUP.instantiate()
	controller.add_child(pickup)
	pickup.connect("has_picked_up", func(_what: Node) -> void:
		controller.trigger_haptic_pulse("haptic", 0.0, 0.5, 0.1, 0.0))

	# A ball so the player can see the controller, which also counts as a fingertip so the
	# touch steps (knead, roll, pinch) can be done with the controller.
	var ball := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = CONTROLLER_BALL_RADIUS
	sphere.height = CONTROLLER_BALL_RADIUS * 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.55, 0.2)
	sphere.material = material
	ball.mesh = sphere
	controller.add_child(ball)

	var tip := Area3D.new()
	tip.add_to_group(&"finger_tip")
	var shape := CollisionShape3D.new()
	var tip_shape := SphereShape3D.new()
	tip_shape.radius = CONTROLLER_BALL_RADIUS
	shape.shape = tip_shape
	tip.add_child(shape)
	controller.add_child(tip)
	print("[controllers] added grabbing for the %s controller" % side)
	return controller


func _right_profile() -> String:
	var tracker := XRServer.get_tracker(&"right_hand") as XRPositionalTracker
	return tracker.profile if tracker != null else "none"
