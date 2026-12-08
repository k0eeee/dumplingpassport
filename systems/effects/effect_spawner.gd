class_name EffectSpawner
extends Node3D
## Spawns the one-shot effects from assets/effects/ where something happens.
##
## Put one near the scene root, with no rotation or scale. Effects are added as its
## children and remove themselves when they finish.
##
##   spawner.sparkle_at(pierogi.global_position)      # a step was done well
##   spawner.flour_puff_at(dough.global_position)     # kneading or dusting
##   spawner.water_drip_at(cloth.global_position)     # squeezing the potato cloth
##
## Set "manager" and it also sparkles by itself whenever a step is completed without
## a mistake, at the position of "step_anchor" (or at the spawner if there is none).

@export var sparkle_scene: PackedScene = preload("res://assets/effects/sparkle.tscn")
@export var flour_puff_scene: PackedScene = preload("res://assets/effects/flour_puff.tscn")
@export var water_drip_scene: PackedScene = preload("res://assets/effects/water_drip.tscn")
## Path to the RecipeManager node, e.g. ../RecipeManager.
@export var manager_path: NodePath

## Where the sparkle appears when a step is completed, e.g. the dumpling or work area.
## Set it from code.
var step_anchor: Node3D
var manager: RecipeManager

var _mistake_in_step: bool = false


## The EffectSpawner of the current scene, for scripts that have no path to it:
##   EffectSpawner.find_in(get_tree()).flour_puff_at(position)
static func find_in(tree: SceneTree) -> EffectSpawner:
	return tree.get_first_node_in_group(&"effect_spawner") as EffectSpawner


func _ready() -> void:
	add_to_group(&"effect_spawner")
	if manager == null and not manager_path.is_empty():
		manager = get_node_or_null(manager_path) as RecipeManager
	if manager != null:
		manager.step_started.connect(_on_step_started)
		manager.mistake_made.connect(_on_mistake_made)
		manager.step_completed.connect(_on_step_completed)


func sparkle_at(world_position: Vector3) -> GPUParticles3D:
	return _spawn(sparkle_scene, world_position)


func flour_puff_at(world_position: Vector3) -> GPUParticles3D:
	return _spawn(flour_puff_scene, world_position)


func water_drip_at(world_position: Vector3) -> GPUParticles3D:
	return _spawn(water_drip_scene, world_position)


func _spawn(scene: PackedScene, world_position: Vector3) -> GPUParticles3D:
	if scene == null:
		return null
	var effect := scene.instantiate() as GPUParticles3D
	if effect == null:
		push_warning("EffectSpawner: the effect scene must have a GPUParticles3D as its root.")
		return null
	add_child(effect)
	effect.global_position = world_position
	effect.restart()
	effect.finished.connect(effect.queue_free)
	return effect


func _on_step_started(_index: int, _step: RecipeStep) -> void:
	_mistake_in_step = false


func _on_mistake_made(_reason: StringName, _step: RecipeStep) -> void:
	_mistake_in_step = true


func _on_step_completed(_index: int, _step: RecipeStep) -> void:
	if _mistake_in_step:
		return
	var anchor: Node3D = self
	if is_instance_valid(step_anchor):
		anchor = step_anchor
	sparkle_at(anchor.global_position)
	Sfx.play_at(get_tree(), Sfx.SPARKLE, anchor.global_position, -4.0)
