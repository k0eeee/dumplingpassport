class_name FillingSpoon
extends Node3D
## A spoon that picks filling up from a bowl and tips it onto the dough.
##
## Use it through scenes/systems/filling_spoon.tscn. It shows the spoon model's
## "filling" node while loaded and hides it again when tipped. Tipping drops a
## filling_blob onto the target (for example a dough circle).
##
## The interaction code decides WHEN to scoop (spoon dipped in the bowl) and tip
## (spoon turned over the dough); this script does the rest:
##   spoon.scoop_from(bowl)
##   spoon.tip_onto(dough_circle)

## The spoon picked up a scoop (true) or was emptied (false).
signal loaded_changed(loaded: bool)
## A filling blob was placed. The blob is a child of the tip target.
signal filling_placed(blob: Node3D)

## Scene dropped on the dough when the spoon is tipped, e.g. assets/models/filling_blob.tscn.
@export var blob_scene: PackedScene

var loaded: bool = false: set = set_loaded

var _filling: Node3D


func _ready() -> void:
	_filling = find_child("filling", true, false) as Node3D
	if _filling == null:
		push_warning("FillingSpoon: no node called 'filling' found in the spoon model.")
	_apply_loaded()


## Takes a scoop from the bowl. Returns false if the spoon is already loaded or the bowl is empty.
func scoop_from(bowl: FillingBowl) -> bool:
	if loaded or bowl == null:
		return false
	if not bowl.take_scoop():
		return false
	loaded = true
	return true


## Tips the spoon onto target: hides the spoon's filling and puts a filling blob
## there. world_position is where the blob lands; leave it out to use the spot where
## the spoon's filling is now. Returns the new blob, or null if nothing was tipped.
func tip_onto(target: Node3D, world_position: Vector3 = Vector3.INF) -> Node3D:
	if not loaded or target == null:
		return null
	if blob_scene == null:
		push_warning("FillingSpoon: blob_scene is not set, so no filling blob can be placed.")
		return null
	var blob := blob_scene.instantiate() as Node3D
	if blob == null:
		push_warning("FillingSpoon: blob_scene must have a Node3D as its root.")
		return null

	var spawn_position := world_position
	if not spawn_position.is_finite():
		spawn_position = _filling.global_position if _filling != null else global_position

	loaded = false
	target.add_child(blob)
	blob.global_position = spawn_position
	filling_placed.emit(blob)
	return blob


func set_loaded(value: bool) -> void:
	if loaded == value:
		return
	loaded = value
	_apply_loaded()
	loaded_changed.emit(loaded)


func _apply_loaded() -> void:
	if _filling != null:
		_filling.visible = loaded
