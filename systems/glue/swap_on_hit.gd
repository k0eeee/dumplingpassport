class_name SwapOnHit
extends Area3D
## Turns an ingredient into its prepared version when a tool hits it a few times:
## an onion into chopped onion, a potato into a peeled potato, an egg into shells and
## a raw egg.
##
## Add it as a child of the ingredient's pickable, give it a CollisionShape3D a little
## bigger than the ingredient, and fill in the Inspector:
##   onion  : Tool Group "knife",     Result Scenes [chopped_onion.tscn]
##   potato : Tool Group "peeler",    Result Scenes [peeled_potato.tscn]
##   egg    : Tool Group "bowl_rim",  Result Scenes [egg_shells.tscn, raw_egg.tscn]
## The tool needs an Area3D in that group (put the group on the knife's blade, the
## peeler's blade, or the rim of the mixing bowl).
##
## Pair it with IngredientCollector: set Result Group to the name the bowl is waiting
## for (e.g. "chopped_onion") and the swapped ingredient joins that group.

## The prepared version is on the table now.
signal swapped

## Only things in this group count as a hit (looked for on the thing that touched us
## and a few nodes above it).
@export var tool_group: StringName = &"knife"
## How many separate hits it takes.
@export var hits_needed: int = 3
## What appears in place of the ingredient. Several scenes are stacked a little apart.
@export var result_scenes: Array[PackedScene] = []
## The ingredient's model, hidden after the swap. Empty = the first model-like child of
## the parent.
@export var old_model: NodePath
## The swapped ingredient joins this group (so a bowl can ask for "chopped_onion").
@export var result_group: StringName = &""
## Seconds before another hit can count, so one slow cut is not five hits.
@export var hit_cooldown: float = 0.35

var _hits: int = 0
var _last_hit_msec: int = -100000
var _done: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0xFFFFF  # notice bodies and areas on every layer
	monitoring = true
	body_entered.connect(_on_touched)
	area_entered.connect(_on_touched)


func _on_touched(node: Node) -> void:
	if _done or not _matches(node):
		return
	var now := Time.get_ticks_msec()
	if now - _last_hit_msec < int(hit_cooldown * 1000.0):
		return
	_last_hit_msec = now
	_hits += 1
	if _hits >= hits_needed:
		_swap()


func _swap() -> void:
	_done = true
	set_deferred("monitoring", false)
	var holder := get_parent() as Node3D
	if holder == null:
		return
	var old := get_node_or_null(old_model) as Node3D
	if old == null:
		old = _guess_model(holder)
	var start_transform := holder.global_transform
	if old != null:
		start_transform = old.global_transform
		old.visible = false

	for i in result_scenes.size():
		if result_scenes[i] == null:
			continue
		var model := result_scenes[i].instantiate() as Node3D
		if model == null:
			continue
		holder.add_child(model)
		model.global_transform = start_transform
		model.global_position += Vector3(0.0, 0.02 * i, 0.0)
		_pop(model)

	if result_group != &"":
		holder.add_to_group(result_group)
	swapped.emit()


## A quick grow-in so the swap does not look like a glitch.
func _pop(model: Node3D) -> void:
	var target := model.scale
	model.scale = target * 0.7
	create_tween().tween_property(model, "scale", target, 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The ingredient's model: the first child that is a plain Node3D (not a collision
## shape, a physics body, a label or this trigger).
func _guess_model(holder: Node3D) -> Node3D:
	for child in holder.get_children():
		if child == self or child is CollisionShape3D or child is CollisionObject3D:
			continue
		if child is Label3D:
			continue
		if child is Node3D:
			return child
	return null


func _matches(node: Node) -> bool:
	var current := node
	for i in 4:
		if current == null:
			return false
		if current.is_in_group(tool_group):
			return true
		current = current.get_parent()
	return false
