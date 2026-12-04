class_name FillingBowl
extends Stock
## A bowl of filling that shrinks as the player scoops it out.
##
## Use it through scenes/systems/scoopable_bowl.tscn. It shrinks the bowl model's
## "filling" node: full is scale Y 0.3, then 0.2, then 0.1 as the player scoops, and
## it is hidden when empty. The full size is read from the model itself.
##
## The bowl is hollow, so the recipe can also start it empty (set amount to 0) and let
## the player mix the filling: call add_portion() for each ingredient added.

## A scoop was taken. amount_left is what remains in the bowl.
signal scooped(amount_left: float)


## Takes one scoop out of the bowl. Returns false if the bowl is already empty.
func take_scoop() -> bool:
	if not take_portion():
		return false
	scooped.emit(amount)
	return true


func _find_target() -> Node3D:
	return find_child("filling", true, false) as Node3D
