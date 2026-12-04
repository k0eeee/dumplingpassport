class_name RecipeStep
extends Resource
## One step of a recipe, stored as data so every kitchen can share the same system.

## Unique inside its recipe, e.g. &"fold_seal".
## Interaction code uses it to say which step the player finished.
@export var id: StringName = &""

## Short name shown in the UI, e.g. "Fold and seal".
@export var title: String = ""

## Hint the guide character shows in learn mode. Hidden in challenge mode.
@export_multiline var hint: String = ""

@export_group("Culture card")
## If set, a culture card with this title pops up when the step is completed.
@export var culture_title: String = ""
@export_multiline var culture_body: String = ""
## A word to learn, e.g. "ser = cheese".
@export var culture_word: String = ""
