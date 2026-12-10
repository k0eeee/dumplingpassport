class_name StepTouchTrigger
extends Area3D
## Completes a recipe step when something touches this area.
##
## Add it as a child of the object being worked on (e.g. the dough ball), give it a
## CollisionShape3D, and fill in the Inspector. Examples:
##   make_dough : Toucher Group "finger_tip", Touches Needed 5, Flour Puff on
##   roll_dough : Toucher Group "rolling_pin", Hold Seconds 1.0
##   cut_circles: Toucher Group "glass"
##   add_filling: Toucher Group "spoon", Action TIP_FILLING
##   fold_seal  : Toucher Group "finger_tip", Touches Needed 3, Action SEAL,
##                Required Pose "Index Pinch"
## On the filling bowl, a trigger with Action SCOOP (and no Step Id) fills the spoon.
## Action ADD_INGREDIENT puts the touching pickable away (it "goes into" the bowl) and,
## if this trigger sits on a filling bowl, fills the bowl up a little each time.
##
## Touches only count while Step Id is the recipe's current step, so the player
## has to follow the recipe in order.

enum Action { NONE, SCOOP, TIP_FILLING, SEAL, ADD_INGREDIENT }

## The recipe step to complete, e.g. "make_dough". Leave empty for a SCOOP trigger.
@export var step_id: StringName = &""
## Only things in this group count (e.g. "finger_tip", "rolling_pin", "glass", "spoon").
## Leave empty to let anything count.
@export var toucher_group: StringName = &""
## How many separate touches are needed (e.g. 5 kneads).
@export var touches_needed: int = 1
## How long each touch must last, in seconds. 0 = a quick tap is enough.
@export var hold_seconds: float = 0.0
## Puff flour at this spot on every touch (nice for kneading).
@export var flour_puff: bool = false
## Drip water at this spot on every touch (nice for squeezing the grated potato).
@export var water_drip: bool = false
## Something extra to do on the final touch.
@export var action: Action = Action.NONE
## Only count a fingertip touch while that hand is making this pose, e.g. "Index Pinch"
## or "Fist" (names from the Hand Pose Detector). Leave empty for any touch.
@export var required_pose: String = ""
## Give a short vibration on each touch (works with Touch controllers; tracked hands
## have nothing to vibrate, so it is simply skipped).
@export var haptics: bool = true
## Optional: hide this node when the step is done (e.g. the dough ball model).
## If empty, the model shown by an earlier trigger on the same object is hidden instead.
@export var hide_when_done: NodePath
## Optional: show this model in the same place when the step is done (e.g. dough_sheet.tscn).
@export var show_when_done: PackedScene
## How far the model from "Show When Done" floats above the pickable, so it does not clip into
## the board it lies on, in metres.
@export var model_lift: float = 0.02
## Optional: make this hidden node visible when the step is done (e.g. the cookable pierogi
## that was hidden inside the dough ball all along).
@export var reveal_when_done: NodePath
## SCOOP only: the spoon can only scoop once the bowl is full (e.g. Poland, where the
## player has to add potato, cheese and onion before there is any filling to scoop).
@export var scoop_only_when_full: bool = false
## Optional: something that is hidden (and can't be touched or grabbed) until this trigger
## is done, then appears. E.g. Poland's dough ball, which appears once flour, egg and water
## have been put on the chopping board (Action ADD_INGREDIENT, Touches Needed 3).
@export var spawn_when_done: NodePath

var _touches: int = 0
var _holding: Dictionary = {}  # node -> seconds touched so far
var _done: bool = false
var _last_blob: Node3D  # filling dropped by the spoon on this trigger
var _inside: Dictionary = {}  # toucher -> was it already making the pose last frame


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0xFFFFF  # notice bodies and areas on every layer
	monitoring = true
	body_entered.connect(_on_entered)
	area_entered.connect(_on_entered)
	body_exited.connect(_on_exited)
	area_exited.connect(_on_exited)
	if not spawn_when_done.is_empty():
		_set_spawned.call_deferred(false)


func _physics_process(delta: float) -> void:
	if required_pose != "":
		_check_poses()
	if hold_seconds <= 0.0 or _holding.is_empty():
		return
	for node in _holding.keys():
		if not is_instance_valid(node):
			_holding.erase(node)
			continue
		_holding[node] += delta
		if _holding[node] >= hold_seconds:
			_holding.erase(node)
			_count_touch(node)


func _on_entered(node: Node) -> void:
	if _done or not _matches(node) or not _is_my_turn():
		return
	if required_pose != "":
		# Counted in _check_poses() when the hand makes the pose while touching.
		_inside[node] = false
		return
	if hold_seconds > 0.0:
		_holding[node] = 0.0
	else:
		_count_touch(node)


func _on_exited(node: Node) -> void:
	_holding.erase(node)
	_inside.erase(node)


## Counts a touch each time a hand that is inside starts making required_pose.
func _check_poses() -> void:
	for node in _inside.keys():
		if not is_instance_valid(node):
			_inside.erase(node)
			continue
		var posing := _hand_pose(node) == required_pose
		if posing and not _inside[node]:
			_count_touch(node)
		_inside[node] = posing


## The pose the hand that owns this node is making ("" if none or not a hand).
## The starter's hand script keeps the current pose in a "gesture" variable.
func _hand_pose(node: Node) -> String:
	var current := node
	while current != null:
		if "gesture" in current:
			return str(current.get("gesture"))
		current = current.get_parent()
	return ""


func _count_touch(toucher: Node) -> void:
	if _done or not _is_my_turn():
		return

	if action == Action.SCOOP:
		var spoon = _find(toucher, "FillingSpoon")
		var bowl = _find(get_parent(), "FillingBowl")
		if spoon != null and bowl != null:
			if scoop_only_when_full and bowl.amount < 0.999:
				return  # not every ingredient is in yet
			spoon.scoop_from(bowl)
		return  # scooping never completes a step on its own

	if action == Action.TIP_FILLING:
		var spoon = _find(toucher, "FillingSpoon")
		if spoon == null or not spoon.loaded:
			return  # an empty spoon doesn't count
		_last_blob = spoon.tip_onto(get_parent(), global_position)
		if _last_blob != null:
			_last_blob.add_to_group(&"dropped_filling")

	if action == Action.ADD_INGREDIENT:
		var mix_bowl = _find(get_parent(), "FillingBowl")
		if mix_bowl != null:
			mix_bowl.add_portion()
		_put_away(toucher)
		if step_id == &"":
			_buzz(toucher)
			if flour_puff:
				var puff_effects := EffectSpawner.find_in(get_tree())
				if puff_effects != null:
					puff_effects.flour_puff_at(global_position)
			_touches += 1
			if _touches >= touches_needed and not spawn_when_done.is_empty():
				_done = true
				_set_spawned(true)
			return  # adding ingredients outside a step never completes a step

	var effects := EffectSpawner.find_in(get_tree())
	if flour_puff and effects != null:
		effects.flour_puff_at(global_position)
	if water_drip and effects != null:
		effects.water_drip_at(global_position)

	_buzz(toucher)
	_touches += 1
	if _touches < touches_needed:
		return

	if action == Action.SEAL:
		var cookable = _find(get_parent(), "Cookable")
		if cookable != null:
			cookable.seal()

	_finish(effects)


func _finish(effects: EffectSpawner) -> void:
	var manager := RecipeManager.find_in(get_tree())
	if manager == null:
		return
	if effects != null:
		effects.step_anchor = self  # sparkle appears here
	if manager.complete_step(step_id):
		_done = true
		_swap_model()
		if not spawn_when_done.is_empty():
			_set_spawned(true)


func _swap_model() -> void:
	if show_when_done == null and hide_when_done.is_empty() and reveal_when_done.is_empty():
		return
	var holder := get_parent()
	# Hide the model an earlier trigger showed (e.g. the dough sheet before the circle).
	var shown = holder.get_meta(&"shown_model", null)
	var old := get_node_or_null(hide_when_done) as Node3D
	if old == null and is_instance_valid(shown):
		old = shown
	if old != null:
		old.visible = false
	# The next model has its own filling, so hide any blob a spoon dropped on this object.
	for child in holder.get_children():
		if child is Node3D and child.is_in_group(&"dropped_filling"):
			(child as Node3D).visible = false
	if show_when_done != null:
		var model := show_when_done.instantiate() as Node3D
		holder.add_child(model)
		model.position.y += model_lift
		if old != null:
			model.global_transform = old.global_transform
		holder.set_meta(&"shown_model", model)
	var reveal := get_node_or_null(reveal_when_done) as Node3D
	if reveal != null:
		reveal.visible = true
		holder.set_meta(&"shown_model", reveal)


## A short vibration on the hand that touched (or both hands for a tool).
func _buzz(toucher: Node) -> void:
	if not haptics:
		return
	var xr := XRServer.primary_interface
	if xr == null:
		return
	var sides := ["left", "right"]
	var current := toucher
	while current != null:
		if current.name == "left" or current.name == "right":
			sides = [String(current.name)]
			break
		current = current.get_parent()
	for side in sides:
		xr.trigger_haptic_pulse("haptic", "/user/hand/" + side, 0.0, 0.4, 0.08, 0.0)


## Hides spawn_when_done and switches it off completely (no physics, no grabbing, its own
## triggers stop), or brings it back.
func _set_spawned(on: bool) -> void:
	var node := get_node_or_null(spawn_when_done)
	if node == null:
		push_warning("StepTouchTrigger: spawn_when_done does not point at a node.")
		return
	if node is Node3D:
		(node as Node3D).visible = on
	node.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


## Drops the pickable the toucher belongs to and hides it, as if it went into the bowl.
func _put_away(toucher: Node) -> void:
	var body := toucher
	while body != null and not (body is RigidBody3D):
		body = body.get_parent()
	if body == null:
		return
	if body.has_method("drop"):
		body.call(&"drop")
	var rigid := body as RigidBody3D
	rigid.visible = false
	rigid.set_deferred(&"freeze", true)
	rigid.set_deferred(&"collision_layer", 0)
	rigid.set_deferred(&"collision_mask", 0)


func _is_my_turn() -> bool:
	if step_id == &"":
		return true  # e.g. scooping can happen at any time
	var manager := RecipeManager.find_in(get_tree())
	if manager == null:
		return false
	var step := manager.current_step()
	return step != null and step.id == step_id


## True if the node, or one of the nodes just above it, is in toucher_group.
func _matches(node: Node) -> bool:
	if toucher_group == &"":
		return true
	var current := node
	for i in 4:
		if current == null:
			return false
		if current.is_in_group(toucher_group):
			return true
		current = current.get_parent()
	return false


## Finds a node with the given class_name under root (or root itself).
func _find(root: Node, type_name: String) -> Node:
	if root == null:
		return null
	if root.get_script() != null and root.get_script().get_global_name() == type_name:
		return root
	for child in root.get_children():
		var found := _find(child, type_name)
		if found != null:
			return found
	return null
