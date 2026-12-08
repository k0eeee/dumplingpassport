class_name StepHighlighter
extends Node
## Learn mode: floats a bobbing arrow over the objects the current step needs.
##
## It listens to a RecipeManager. When a step starts it looks up the names in the step's
## "highlight" list, finds those nodes in the current scene (for example "Flour") and puts an
## arrow above each one. The arrow is a child of the object, so it follows it when picked up
## and disappears with it. The arrows go away when the step is completed, and they are not shown
## at all in challenge mode (hints off).
##
## Add it next to a RecipeManager and point "manager_path" at it.

const MARKER_NAME := "StepHighlightArrow"

## Path to the RecipeManager node, e.g. ../RecipeManager.
@export var manager_path: NodePath
## Follow the Hints switch from the passport (GameFlow). Turn off for test scenes.
@export var use_game_flow: bool = true
## Show the arrows even when GameFlow says hints are off (only used with use_game_flow off).
@export var enabled: bool = true
## Arrow colour. Warm yellow so it stands out on the cream and raspberry kitchens.
@export var color: Color = Color(1.0, 0.82, 0.2)
## Height of the arrow above the top of the object, in metres.
@export var gap: float = 0.07
## How far the arrow bobs up and down, in metres.
@export var bob_height: float = 0.025
@export var bob_seconds: float = 0.6

var manager: RecipeManager

var _material: StandardMaterial3D
var _mesh: CylinderMesh
var _markers: Array[Node3D] = []


func _ready() -> void:
	manager = get_node_or_null(manager_path) as RecipeManager
	if manager == null:
		push_warning("StepHighlighter: no RecipeManager found. Set manager_path.")
		return
	manager.step_started.connect(_on_step_started)
	manager.step_completed.connect(_on_step_completed)
	manager.recipe_completed.connect(_on_recipe_completed)
	_build_arrow()
	# A recipe that auto-starts has already started its first step, and the scene is still
	# loading, so wait a frame before looking for the objects.
	_show_current_step.call_deferred()


## Removes every arrow that is on screen.
func clear() -> void:
	for marker in _markers:
		if is_instance_valid(marker):
			marker.queue_free()
	_markers.clear()


func _show_current_step() -> void:
	if manager.running and manager.current_index >= 0 and manager.recipe != null:
		_show_for(manager.recipe.steps[manager.current_index])


func _on_step_started(_index: int, step: RecipeStep) -> void:
	_show_for(step)


func _on_step_completed(_index: int, _step: RecipeStep) -> void:
	clear()


func _on_recipe_completed(_recipe: Recipe) -> void:
	clear()


func _show_for(step: RecipeStep) -> void:
	clear()
	if not _is_on() or step == null:
		return
	for object_name in step.highlight:
		var target := _find_object(object_name)
		if target != null:
			_add_arrow(target)


func _is_on() -> bool:
	if use_game_flow:
		return GameFlow.hints_enabled
	return enabled


## A direct child of the scene root wins, so a prop with the same name inside another model
## cannot be picked by mistake.
func _find_object(object_name: String) -> Node3D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		scene = get_tree().root
	var found := scene.get_node_or_null(object_name)
	if found == null:
		found = scene.find_child(object_name, true, false)
	return found as Node3D


func _build_arrow() -> void:
	_material = StandardMaterial3D.new()
	_material.albedo_color = color
	_material.emission_enabled = true
	_material.emission = color
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.no_depth_test = true
	_mesh = CylinderMesh.new()
	_mesh.top_radius = 0.0
	_mesh.bottom_radius = 0.025
	_mesh.height = 0.05
	_mesh.radial_segments = 12
	_mesh.material = _material


func _add_arrow(target: Node3D) -> void:
	var marker := Node3D.new()
	marker.name = MARKER_NAME
	var arrow := MeshInstance3D.new()
	arrow.mesh = _mesh
	# The cone's tip points up by default, so flip it to point down at the object.
	arrow.rotation.z = PI
	marker.add_child(arrow)
	target.add_child(marker)
	var base_y := _top_of(target) + gap
	marker.position = Vector3(0.0, base_y, 0.0)
	_markers.append(marker)
	var tween := marker.create_tween().set_loops()
	tween.tween_property(marker, "position:y", base_y + bob_height, bob_seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(marker, "position:y", base_y, bob_seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Highest point of the object's meshes, in the object's own space.
func _top_of(target: Node3D) -> float:
	var top := 0.0
	var found := false
	var to_local := target.global_transform.affine_inverse()
	for child in target.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := child as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var box := mesh_instance.get_aabb()
		var local := to_local * mesh_instance.global_transform
		for corner in 8:
			var point := local * box.get_endpoint(corner)
			if not found or point.y > top:
				top = point.y
				found = true
	return top if found else 0.1
