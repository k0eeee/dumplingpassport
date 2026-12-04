extends Node3D
## A cute dumpling guide that floats by the cooking station.
##
## It always turns to face the player, bobs gently up and down, does a little
## squash-and-stretch hop on every new step, shakes "no" when there's a mistake,
## and spins happily when the dish is finished. It finds the RecipeManager by
## itself, so it only needs to be dropped into a kitchen.
##
## Put the model (with its face) inside a child Node3D called "Model".

@export var bob_height: float = 0.01   ## how far it floats up and down, in metres
@export var bob_speed: float = 0.5     ## bobs per second
@export var face_player: bool = true   ## always turn towards the player's head

@onready var _model: Node3D = $Model

var _time: float = 0.0
var _base_y: float = 0.0


func _ready() -> void:
	_base_y = _model.position.y
	var manager := RecipeManager.find_in(get_tree())
	if manager != null:
		manager.step_started.connect(_on_step_started)
		manager.mistake_made.connect(_on_mistake_made)
		manager.recipe_completed.connect(_on_recipe_completed)


func _process(delta: float) -> void:
	_time += delta
	_model.position.y = _base_y + sin(_time * bob_speed * TAU) * bob_height

	if face_player:
		var camera := get_viewport().get_camera_3d()
		if camera != null:
			var target := camera.global_position
			target.y = global_position.y  # only turn left/right, never tilt
			if global_position.distance_to(target) > 0.01:
				look_at(target, Vector3.UP, true)


## Little hop: squash, stretch, settle.
func hop() -> void:
	var t := create_tween()
	t.tween_property(_model, "scale", Vector3(1.2, 0.8, 1.2), 0.08)
	t.tween_property(_model, "scale", Vector3(0.9, 1.15, 0.9), 0.1)
	t.tween_property(_model, "scale", Vector3.ONE, 0.15) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Shake "no" side to side.
func shake() -> void:
	var t := create_tween()
	t.tween_property(_model, "rotation:z", 0.25, 0.07)
	t.tween_property(_model, "rotation:z", -0.25, 0.1)
	t.tween_property(_model, "rotation:z", 0.15, 0.08)
	t.tween_property(_model, "rotation:z", 0.0, 0.1)


## Happy spin.
func celebrate() -> void:
	var t := create_tween()
	t.tween_property(_model, "rotation:y", _model.rotation.y + TAU, 0.8) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(hop)


func _on_step_started(_index: int, _step: RecipeStep) -> void:
	hop()


func _on_mistake_made(_reason: StringName, _step: RecipeStep) -> void:
	shake()


func _on_recipe_completed(_recipe: Recipe) -> void:
	celebrate()
