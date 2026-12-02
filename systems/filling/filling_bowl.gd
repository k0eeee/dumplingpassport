class_name FillingBowl
extends Node3D
## A bowl of filling that shrinks as the player scoops it out.
##
## Use it through scenes/systems/scoopable_bowl.tscn. It drives the "filling" node of
## the bowl model: full size at amount 1, shrinking as amount drops, hidden at 0.
## The full size is read from the model itself, so it keeps whatever scale the
## artist gave it.

## Amount changed (1 = full, 0 = empty).
signal amount_changed(amount: float)
## A scoop was taken. amount_left is what remains in the bowl.
signal scooped(amount_left: float)
## The last of the filling was taken.
signal emptied

## 1 = full bowl, 0 = empty.
@export_range(0.0, 1.0, 0.01) var amount: float = 1.0: set = set_amount
## How many scoops a full bowl gives.
@export var scoops_per_bowl: int = 6

var _filling: Node3D
var _full_scale: Vector3 = Vector3.ONE


func _ready() -> void:
	_filling = find_child("filling", true, false) as Node3D
	if _filling == null:
		push_warning("FillingBowl: no node called 'filling' found in the bowl model.")
		return
	_full_scale = _filling.scale
	_apply_amount()


func is_empty() -> bool:
	return amount <= 0.0


## Takes one scoop out of the bowl. Returns false if the bowl is already empty.
func take_scoop() -> bool:
	if is_empty():
		return false
	set_amount(amount - 1.0 / float(maxi(scoops_per_bowl, 1)))
	scooped.emit(amount)
	return true


func refill() -> void:
	set_amount(1.0)


func set_amount(value: float) -> void:
	var previous := amount
	amount = clampf(value, 0.0, 1.0)
	if amount < 0.001:
		amount = 0.0
	_apply_amount()
	if not is_equal_approx(previous, amount):
		amount_changed.emit(amount)
		if previous > 0.0 and amount <= 0.0:
			emptied.emit()


func _apply_amount() -> void:
	if _filling == null:
		return
	_filling.visible = amount > 0.0
	_filling.scale = Vector3(_full_scale.x, maxf(_full_scale.y * amount, 0.001), _full_scale.z)
