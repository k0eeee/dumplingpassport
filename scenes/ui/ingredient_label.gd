@tool
class_name IngredientLabel
extends Label3D
## Floating name label for an ingredient, e.g. "cebula" with "(onion)" underneath.
##
## It shows the word in the language of the kitchen you're in: it asks the
## RecipeManager which recipe is running and uses that recipe's country.
## In the editor and in sandboxes (no recipe running) it uses preview_country.
## If a kitchen has no word for this ingredient, only the English is shown.

@export var english: String = "onion":
	set(value):
		english = value
		_refresh()
@export var polish: String = "":
	set(value):
		polish = value
		_refresh()
@export var lithuanian: String = "":
	set(value):
		lithuanian = value
		_refresh()
@export var filipino: String = "":
	set(value):
		filipino = value
		_refresh()
## Which language to show when no recipe is running (editor, sandboxes).
@export_enum("Poland", "Lithuania", "Philippines") var preview_country: String = "Poland":
	set(value):
		preview_country = value
		_refresh()

var _country: String = ""


func _ready() -> void:
	_country = preview_country
	if not Engine.is_editor_hint():
		var manager := RecipeManager.find_in(get_tree())
		if manager != null:
			manager.recipe_started.connect(_on_recipe_started)
			if manager.recipe != null:
				_country = manager.recipe.country
	_refresh()


func _on_recipe_started(recipe: Recipe) -> void:
	_country = recipe.country
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	var country := preview_country if Engine.is_editor_hint() else _country
	var local := _local_word(country)
	if local == "" or local == english:
		text = english
	else:
		text = "%s\n(%s)" % [local, english]


func _local_word(country: String) -> String:
	match country:
		"Poland":
			return polish
		"Lithuania":
			return lithuanian
		"Philippines":
			return filipino
	return ""
