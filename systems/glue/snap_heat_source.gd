class_name SnapHeatSource
extends Node
## Heats a pot while it sits in an XR Tools snap zone, such as the stove burner.
##
## Drop it into the kitchen scene next to the burner's snap zone and set the path.
## When a pot (a scene with a CookingPot inside) snaps in, it starts to boil; when it is
## lifted out, it stops. Dumplings in the pot cook only while it boils.

## Path to the XRToolsSnapZone on the burner.
@export var snap_zone_path: NodePath

var _pots: Array[CookingPot] = []


func _ready() -> void:
	var zone := get_node_or_null(snap_zone_path)
	if zone == null or not zone.has_signal("has_picked_up"):
		push_warning("SnapHeatSource: snap_zone_path must point at an XRToolsSnapZone.")
		return
	zone.connect("has_picked_up", _on_snapped)
	zone.connect("has_dropped", _on_dropped)


func _on_snapped(what: Node3D) -> void:
	_pots.clear()
	for candidate in get_tree().get_nodes_in_group(&"cooking_pot"):
		var pot := candidate as CookingPot
		if pot != null and (pot == what or what.is_ancestor_of(pot)):
			pot.heated = true
			_pots.append(pot)


func _on_dropped() -> void:
	for pot in _pots:
		if is_instance_valid(pot):
			pot.heated = false
	_pots.clear()
