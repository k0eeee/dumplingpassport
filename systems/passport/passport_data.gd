extends Node
## Autoload "PassportData": remembers which stamps the player has earned and with how many stars.
##
## A recipe earns its stamp the first time it is finished (1 star or more). Replaying
## it only ever raises the stars, never lowers them. The result is saved to disk, so
## the passport is still there next time the game starts.
##
## The star and stamp UI only needs to read from here and listen to the signals:
##   PassportData.get_stars(&"pierogi_ruskie")    # 0 to 3, where 0 means no stamp yet
##   PassportData.has_stamp(&"pierogi_ruskie")
##   PassportData.stamp_count()
##   PassportData.stamp_earned.connect(_on_stamp_earned)

## A recipe got its stamp for the first time.
signal stamp_earned(recipe_id: StringName, stars: int)
## A recipe that already had a stamp was finished again with more stars.
signal stars_improved(recipe_id: StringName, stars: int)
## Anything in the passport changed. Handy for refreshing the whole passport page.
signal passport_changed

const SAVE_PATH := "user://passport.cfg"
const SECTION := "stars"
const MAX_STARS := 3

## Set to false to stop a test run from reading or writing the real save file.
var persist: bool = true

var _stars: Dictionary = {}  # recipe id (as a String) -> best stars (int)


func _ready() -> void:
	load_passport()


## Records a finished dish. Returns true if this earned the recipe's stamp for the
## first time. Results of 0 stars are ignored, and a result that is not better than
## the best so far changes nothing.
func record_result(recipe_id: StringName, stars: int) -> bool:
	stars = clampi(stars, 0, MAX_STARS)
	if stars == 0:
		return false
	var key := String(recipe_id)
	var previous: int = _stars.get(key, 0)
	if stars <= previous:
		return false

	_stars[key] = stars
	if previous == 0:
		stamp_earned.emit(recipe_id, stars)
	else:
		stars_improved.emit(recipe_id, stars)
	passport_changed.emit()
	save_passport()
	return previous == 0


## Best stars for a recipe, from 0 (no stamp) to 3.
func get_stars(recipe_id: StringName) -> int:
	return _stars.get(String(recipe_id), 0)


func has_stamp(recipe_id: StringName) -> bool:
	return get_stars(recipe_id) > 0


func stamp_count() -> int:
	return _stars.size()


## Ids of every recipe that has a stamp.
func get_stamped_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for key in _stars.keys():
		ids.append(StringName(key))
	return ids


## Wipes all stamps and stars.
func reset() -> void:
	_stars.clear()
	passport_changed.emit()
	save_passport()


func save_passport() -> void:
	if not persist:
		return
	var config := ConfigFile.new()
	for key in _stars.keys():
		config.set_value(SECTION, key, _stars[key])
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("PassportData: could not save the passport (error %d)." % error)


func load_passport() -> void:
	_stars.clear()
	if not persist:
		return
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK or not config.has_section(SECTION):
		return
	for key in config.get_section_keys(SECTION):
		var stars := clampi(int(config.get_value(SECTION, key, 0)), 0, MAX_STARS)
		if stars > 0:
			_stars[key] = stars
	passport_changed.emit()
