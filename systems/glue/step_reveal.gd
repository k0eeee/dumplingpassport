class_name StepReveal
extends Node
## Keeps an object hidden and out of reach until a recipe step is completed.
##
## Use it for things that should only appear once the player has earned them, for example the
## dough ball in Poland, which appears on the chopping board after the flour, egg and water
## have been put on it. Add it to the kitchen, point "target" at the pickable and set the step.
## Until the step is done the target is invisible, frozen and has no collision. When the step
## is completed it appears (at "appear_at" if set) and works as normal.

## The step that must be completed first, e.g. "mix_dough".
@export var step_id: StringName = &""
## The pickable to hide, e.g. ../DoughBall.
@export var target: NodePath
## Optional: where the target appears (it is put just above this node). Leave empty to keep
## it where it already is.
@export var appear_at: NodePath
## How far above appear_at the target appears, in metres.
@export var lift: float = 0.06

var _body: RigidBody3D
var _layer: int = 0
var _mask: int = 0


func _ready() -> void:
	_body = get_node_or_null(target) as RigidBody3D
	if _body == null:
		push_warning("StepReveal: target must be a RigidBody3D (a pickable).")
		return
	_layer = _body.collision_layer
	_mask = _body.collision_mask
	_hide.call_deferred()
	var manager := RecipeManager.find_in(get_tree())
	if manager != null:
		manager.step_completed.connect(_on_step_completed)


func _hide() -> void:
	_body.visible = false
	_body.freeze = true
	_body.collision_layer = 0
	_body.collision_mask = 0


func _on_step_completed(_index: int, step: RecipeStep) -> void:
	if step.id != step_id or _body == null or _body.visible:
		return
	var spot := get_node_or_null(appear_at) as Node3D
	if spot != null:
		_body.global_position = spot.global_position + Vector3.UP * lift
	_body.collision_layer = _layer
	_body.collision_mask = _mask
	_body.freeze = false
	_body.visible = true
