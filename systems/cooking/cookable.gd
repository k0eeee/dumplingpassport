class_name Cookable
extends Node3D
## Makes a dumpling cook: raw -> cooked -> burnt.
##
## Use it through a scene that has the dumpling model in a child node called "Model"
## (see scenes/systems/cookable_pierogi.tscn). While cooking, a timer raises
## cook_amount from 0 (raw) to 1 (cooked) to 2 (burnt) and writes it to the
## "cook_amount" shader parameter of every shader material on the model's mesh, so a
## model with several cooking surfaces (a dumpling and its filling) cooks as one.
##
## If the dumpling was not sealed, it bursts after burst_delay_seconds in the water:
## the model is swapped for burst_scene in the same spot, and cooking carries on.
##
## Wrap this scene in a pickable to make it grabbable. The CookingPot starts and
## stops cooking by itself when the dumpling is inside it.

## The cook state changed (raw, cooked or burnt).
signal cook_state_changed(state: CookState)
## The dumpling was not sealed and has just burst.
signal burst

enum CookState { RAW, COOKED, BURNT }

const SHADER_PARAM := &"cook_amount"
const MAX_COOK_AMOUNT := 2.0

## Scene to swap in when the dumpling bursts, e.g. assets/models/burst_pierogi.tscn.
@export var burst_scene: PackedScene
## The mistake to report when it bursts. Pierogi and cepelinai "burst"; siomai "opened".
## CookWatcher passes this on to the recipe, so it must match a key in the recipe's
## mistake_messages.
@export var burst_mistake: StringName = &"burst"
## Seconds of cooking to go from raw (0) to cooked (1).
@export var raw_to_cooked_seconds: float = 30.0
## Seconds of cooking to go from cooked (1) to burnt (2).
@export var cooked_to_burnt_seconds: float = 45.0
## cook_amount from which the dumpling counts as cooked.
@export var cooked_from: float = 0.8
## cook_amount from which the dumpling counts as burnt.
@export var burnt_from: float = 1.5
## Seconds in the water before an unsealed dumpling bursts.
@export var burst_delay_seconds: float = 1.5
## Call seal() when the player pinches the edges shut. Stays false until then, so a
## forgotten seal shows up straight away as a burst dumpling.
@export var sealed: bool = false
## 0 raw, 1 cooked, 2 burnt. Can be set directly (the setter updates the visuals).
@export_range(0.0, 2.0, 0.01) var cook_amount: float = 0.0: set = set_cook_amount

var state: CookState = CookState.RAW
var is_cooking: bool = false
var has_burst: bool = false

var _model: Node3D
var _mesh: MeshInstance3D
var _seconds_in_water: float = 0.0
var _warned_material: bool = false


func _ready() -> void:
	add_to_group(&"cookable")
	_model = get_node_or_null("Model") as Node3D
	if _model == null:
		push_warning("Cookable: add the dumpling model as a child node called 'Model'.")
	_bind_mesh()
	_apply_cook_amount()
	_update_state()
	set_process(is_cooking)


func _process(delta: float) -> void:
	_seconds_in_water += delta
	if not sealed and not has_burst and _seconds_in_water >= burst_delay_seconds:
		_burst()

	var seconds := raw_to_cooked_seconds if cook_amount < 1.0 else cooked_to_burnt_seconds
	set_cook_amount(cook_amount + delta / maxf(seconds, 0.01))


func start_cooking() -> void:
	set_cooking(true)


func stop_cooking() -> void:
	set_cooking(false)


func set_cooking(on: bool) -> void:
	is_cooking = on
	set_process(on)


## The player pinched the edges shut.
func seal() -> void:
	sealed = true


func set_cook_amount(value: float) -> void:
	cook_amount = clampf(value, 0.0, MAX_COOK_AMOUNT)
	_apply_cook_amount()
	_update_state()


## The mistake that matches the current cook state: &"undercooked" if raw,
## &"overcooked" if burnt, or &"" if the dumpling is cooked well. Call it when
## the player serves the dish and pass the result to RecipeManager.report_mistake().
func get_cook_mistake() -> StringName:
	match state:
		CookState.RAW:
			return &"undercooked"
		CookState.BURNT:
			return &"overcooked"
	return &""


func _burst() -> void:
	print("Cookable burst: sealed=", sealed, " node=", get_path())
	has_burst = true
	_swap_to_burst_model()
	_show_instead_of_earlier_model()
	Sfx.play_at(get_tree(), Sfx.BURST, global_position)
	burst.emit()


## An unsealed dumpling can burst while this node is still hidden behind an earlier model
## (the dough ball, the half-folded pierogi). Hide that model and show the burst one now.
func _show_instead_of_earlier_model() -> void:
	var holder := get_parent()
	if holder == null or visible:
		return
	var shown = holder.get_meta(&"shown_model", null)
	if is_instance_valid(shown) and shown != self and shown is Node3D:
		(shown as Node3D).visible = false
	for child in holder.get_children():
		if child is Node3D and child.is_in_group(&"dropped_filling"):
			(child as Node3D).visible = false
	for early_name in [&"doughball", &"peeled_potato", &"siomai_wrapper"]:
		var early := holder.get_node_or_null(NodePath(early_name)) as Node3D
		if early != null:
			early.visible = false
	visible = true
	holder.set_meta(&"shown_model", self)


func _swap_to_burst_model() -> void:
	if burst_scene == null:
		push_warning("Cookable: burst_scene is not set, so there is no burst model to swap in.")
		return
	var fresh := burst_scene.instantiate() as Node3D
	if fresh == null:
		push_warning("Cookable: burst_scene must have a Node3D as its root.")
		return

	if _model != null:
		fresh.transform = _model.transform
		_model.name = &"ModelOld"
		_model.visible = false
		_model.queue_free()
	fresh.name = &"Model"
	add_child(fresh)
	_model = fresh
	_bind_mesh()
	_apply_cook_amount()


func _bind_mesh() -> void:
	_mesh = null
	if _model == null:
		return
	if _model is MeshInstance3D:
		_mesh = _model as MeshInstance3D
		return
	var meshes := _model.find_children("*", "MeshInstance3D", true, false)
	if meshes.is_empty():
		push_warning("Cookable: no MeshInstance3D found inside 'Model'.")
		return
	_mesh = meshes[0] as MeshInstance3D


func _apply_cook_amount() -> void:
	if _mesh == null:
		return
	var applied := false
	for surface in _mesh.get_surface_override_material_count():
		var material := _mesh.get_surface_override_material(surface) as ShaderMaterial
		if material != null:
			material.set_shader_parameter(SHADER_PARAM, cook_amount)
			applied = true
	if not applied and not _warned_material:
		_warned_material = true
		push_warning("Cookable: the mesh has no ShaderMaterial override, cannot set cook_amount.")


func _update_state() -> void:
	var new_state := CookState.RAW
	if cook_amount >= burnt_from:
		new_state = CookState.BURNT
	elif cook_amount >= cooked_from:
		new_state = CookState.COOKED
	if new_state != state:
		state = new_state
		cook_state_changed.emit(state)
