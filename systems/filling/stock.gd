class_name Stock
extends Node3D
## Something the player uses up in portions: a bowl of filling, a pile of flour.
##
## It shrinks a node of the model in steps with a small tween and hides it when
## empty. Models have their pivot at the bottom centre, so scaling Y shrinks the
## stock down towards the table. Child classes say which node to shrink by
## overriding _find_target().
##
## With portions = 3 a full stock goes 1 -> 2/3 -> 1/3 -> empty, which for the filling
## bowl is scale Y 0.3 -> 0.2 -> 0.1 -> hidden.

## Amount changed (1 = full, 0 = empty).
signal amount_changed(amount: float)
## One portion was taken. amount_left is what remains.
signal portion_taken(amount_left: float)
## The last portion was taken.
signal emptied

## 1 = full, 0 = empty. Can start at 0 if the player fills it themselves.
@export_range(0.0, 1.0, 0.01) var amount: float = 1.0: set = set_amount
## How many portions a full stock gives.
@export var portions: int = 3
## Seconds the shrink tween takes.
@export var tween_seconds: float = 0.3
## Also make the stock narrower as it shrinks (good for a pile, not for a bowl).
@export var shrink_sideways: bool = false

var _target: Node3D
var _full_scale: Vector3 = Vector3.ONE
var _tween: Tween


func _ready() -> void:
	_target = _find_target()
	if _target == null:
		push_warning("%s: could not find the node to shrink in the model." % name)
		return
	_full_scale = _target.scale
	_apply_amount(false)


func is_empty() -> bool:
	return amount <= 0.0


## Takes one portion. Returns false if the stock is already empty.
func take_portion() -> bool:
	if is_empty():
		return false
	set_amount(amount - 1.0 / float(maxi(portions, 1)))
	portion_taken.emit(amount)
	return true


## Puts one portion back, for example when the player mixes the filling themselves.
func add_portion() -> void:
	set_amount(amount + 1.0 / float(maxi(portions, 1)))


func refill() -> void:
	set_amount(1.0)


func set_amount(value: float) -> void:
	var previous := amount
	amount = clampf(value, 0.0, 1.0)
	if amount < 0.001:
		amount = 0.0
	if is_node_ready():
		_apply_amount(true)
	if not is_equal_approx(previous, amount):
		amount_changed.emit(amount)
		if previous > 0.0 and amount <= 0.0:
			emptied.emit()


## The node whose scale shows how much is left. Child classes override this.
func _find_target() -> Node3D:
	return null


func _apply_amount(animate: bool) -> void:
	if _target == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()

	var sideways := lerpf(0.4, 1.0, amount) if shrink_sideways else 1.0
	var goal := Vector3(
		_full_scale.x * sideways,
		maxf(_full_scale.y * amount, 0.001),
		_full_scale.z * sideways
	)
	if amount > 0.0:
		_target.visible = true

	if not animate:
		_target.scale = goal
		_target.visible = amount > 0.0
		return

	_tween = create_tween()
	_tween.tween_property(_target, "scale", goal, tween_seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if amount <= 0.0:
		_tween.tween_callback(_hide_target)


func _hide_target() -> void:
	_target.visible = false
