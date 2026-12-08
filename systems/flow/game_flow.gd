extends Node
## Moves the player between the start screen (the passport book) and the kitchens,
## and remembers the settings that must survive a scene change.
##
## It is an autoload, so any script can call it:
##   GameFlow.go_to_kitchen(&"cepelinai")   # open a kitchen by recipe id
##   GameFlow.go_to_passport()              # back to the start screen
##   GameFlow.restart_kitchen()             # cook the same dish again
##
## Without a headset, Escape in a kitchen goes back to the passport (the passport button
## needs the VR pointer).
##
## Add a kitchen by putting its scene in KITCHEN_SCENES. A kitchen whose scene file does
## not exist yet is skipped with the kitchen_missing signal, so the start screen can say
## "coming soon" instead of crashing.

## A Visit button was pressed for a kitchen that has no scene yet.
signal kitchen_missing(recipe_id: StringName)
## The Hints switch in the passport changed.
signal hints_changed(enabled: bool)

const START_SCENE := "res://scenes/start/start_screen.tscn"
const KITCHEN_SCENES := {
	&"pierogi_ruskie": "res://scenes/kitchens/poland_kitchen.tscn",
	&"cepelinai": "res://scenes/kitchens/lithuania_kitchen.tscn",
	&"siomai": "res://scenes/kitchens/philippines_kitchen.tscn",
}

## Learn mode (true) shows step hints; challenge mode (false) hides them.
var hints_enabled: bool = true: set = set_hints_enabled
## Which passport page the start screen opens on: 0 cover, 1 stamps, 2 culture cards.
var start_page: int = 0
## The recipe id of the kitchen the player is in, or empty on the start screen.
var current_recipe_id: StringName = &""


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or key.keycode != KEY_ESCAPE:
		return
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		go_to_passport(1)


func has_kitchen(recipe_id: StringName) -> bool:
	return KITCHEN_SCENES.has(recipe_id) and ResourceLoader.exists(KITCHEN_SCENES[recipe_id])


## Opens the kitchen for this recipe. Returns false if that kitchen is not built yet.
func go_to_kitchen(recipe_id: StringName) -> bool:
	if not has_kitchen(recipe_id):
		push_warning("GameFlow: no kitchen scene for '%s' yet." % recipe_id)
		kitchen_missing.emit(recipe_id)
		return false
	current_recipe_id = recipe_id
	get_tree().change_scene_to_file(KITCHEN_SCENES[recipe_id])
	return true


## Goes back to the passport. page: 0 cover, 1 stamps, 2 culture cards.
func go_to_passport(page: int = 1) -> void:
	start_page = page
	current_recipe_id = &""
	get_tree().change_scene_to_file(START_SCENE)


## Reloads the current kitchen so the dish can be cooked again.
func restart_kitchen() -> void:
	get_tree().reload_current_scene()


func set_hints_enabled(value: bool) -> void:
	if value == hints_enabled:
		return
	hints_enabled = value
	hints_changed.emit(value)
