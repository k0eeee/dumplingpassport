class_name IngredientCollector
extends Area3D
## A mixing bowl that completes a recipe step once every ingredient has been dropped in.
##
## Add it as a child of the mixing bowl, give it a CollisionShape3D covering the opening
## of the bowl, and fill in the Inspector. For the Philippines bowl:
##   Step Id         make_filling
##   Required Groups [pork_filling, chopped_shrimp, diced_carrot, chopped_onion, raw_egg]
##   Fill Model      the bowl's hidden "filling" node
## Each ingredient scene (or its pickable) must be in the group it is listed under.
## SwapOnHit can add that group when a tool turns an ingredient into its prepared
## version.
##
## Ingredients only count while Step Id is the recipe's current step, and each group
## only counts once. A counted ingredient disappears into the bowl, and the filling
## model grows with every one.

## Another ingredient went in. added / total shows how far along the bowl is.
signal ingredient_added(group: StringName, added: int, total: int)

## The recipe step to complete when everything is in.
@export var step_id: StringName = &"make_filling"
## One group per ingredient the bowl is waiting for.
@export var required_groups: Array[StringName] = []
## The bowl's hidden filling model. It is shown and grown as ingredients go in.
@export var fill_model: NodePath
## How big the filling is with the first ingredient in (1.0 = full size at the end).
@export_range(0.1, 1.0, 0.05) var start_scale: float = 0.4

var _added: Dictionary = {}  # group -> true
var _done: bool = false
var _full_scale: Vector3 = Vector3.ONE


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0xFFFFF  # notice bodies and areas on every layer
	monitoring = true
	body_entered.connect(_on_entered)
	area_entered.connect(_on_entered)

	var filling := get_node_or_null(fill_model) as Node3D
	if filling != null:
		_full_scale = filling.scale
		filling.visible = false

	# Things dropped in before it was their turn are counted when the step starts.
	var manager := RecipeManager.find_in(get_tree())
	if manager != null:
		manager.step_started.connect(_on_step_started)


func _on_step_started(_index: int, step: RecipeStep) -> void:
	if step.id != step_id:
		return
	# Wait a physics frame so the overlap lists are up to date.
	await get_tree().physics_frame
	for body in get_overlapping_bodies():
		_on_entered(body)
	for area in get_overlapping_areas():
		_on_entered(area)


func _on_entered(node: Node) -> void:
	if _done or not _is_my_turn():
		return
	var item := _find_item(node)
	if item == null:
		return
	var group := _group_of(item)
	if group == &"" or _added.has(group):
		return

	_added[group] = true
	_consume(item)
	_grow_filling()
	ingredient_added.emit(group, _added.size(), required_groups.size())

	if _added.size() >= required_groups.size():
		_finish()


func _finish() -> void:
	_done = true
	var manager := RecipeManager.find_in(get_tree())
	if manager == null:
		return
	var effects := EffectSpawner.find_in(get_tree())
	if effects != null:
		effects.step_anchor = self  # sparkle appears at the bowl
	manager.complete_step(step_id)


## The ingredient disappears into the bowl. A held pickable is let go first.
func _consume(item: Node) -> void:
	if item.has_method("drop_and_free"):
		item.call("drop_and_free")
	else:
		item.queue_free()


func _grow_filling() -> void:
	var filling := get_node_or_null(fill_model) as Node3D
	if filling == null:
		return
	var progress := float(_added.size()) / float(maxi(required_groups.size(), 1))
	filling.visible = true
	create_tween().tween_property(
		filling, "scale", _full_scale * lerpf(start_scale, 1.0, progress), 0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The node (the touched node or one just above it) that is in a still-needed group.
func _find_item(node: Node) -> Node:
	var current := node
	for i in 4:
		if current == null:
			return null
		if _group_of(current) != &"":
			return current
		current = current.get_parent()
	return null


## A group this node is in that the bowl still needs, or empty.
func _group_of(node: Node) -> StringName:
	for group in required_groups:
		if node.is_in_group(group) and not _added.has(group):
			return group
	return &""


func _is_my_turn() -> bool:
	var manager := RecipeManager.find_in(get_tree())
	if manager == null:
		return false
	var step := manager.current_step()
	return step != null and step.id == step_id
