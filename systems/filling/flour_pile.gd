class_name FlourPile
extends Stock
## A pile of flour that shrinks each time the player dusts the dough or the table.
##
## Use it through scenes/systems/flour_pile.tscn. Call take_portion() each time flour
## is used, and spawn a flour puff there (see EffectSpawner.flour_puff_at()).


func _init() -> void:
	portions = 5
	shrink_sideways = true


func _find_target() -> Node3D:
	return get_node_or_null("Model") as Node3D
