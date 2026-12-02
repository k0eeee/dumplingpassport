class_name RecipeResult
extends RefCounted
## The outcome of one finished recipe, handed to the result UI by RecipeScorer.

var recipe_id: StringName = &""
## 0 to 100.
var score: int = 0
## 1 to 3. Finishing a dish always earns at least one star.
var stars: int = 1
## Every mistake reported during the run, in order (repeats included).
## The UI can turn these into tips for improving.
var mistakes: Array[StringName] = []
var elapsed_seconds: float = 0.0
## True if this run earned the recipe's passport stamp for the first time.
var new_stamp: bool = false
