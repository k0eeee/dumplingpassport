class_name CookingPot
extends Node3D
## A pot of water that cooks the dumplings inside it.
##
## Use it through scenes/systems/cooking_pot.tscn. The pot model's "water" node is
## shown, hidden and moved up and down to match water_level (0 = empty, 1 = full).
##
## The pot is boiling when it has water and is heated. Heat it by setting heated
## (for example when the pot snaps onto the stove). Every Cookable inside the
## "CookZone" area cooks while the pot is boiling and pauses when it is not.
## The model's steam and bubbles particles and its boil_sound run only while boiling,
## and they ride up and down with the water surface.

## Boiling started or stopped.
signal boiling_changed(boiling: bool)
signal water_level_changed(level: float)

## How far above the water surface the bubbles sit (matches the pot model).
const BUBBLES_ABOVE_WATER := 0.005

## A dumpling that bounces in and out of the water only splashes once per this many seconds.
const SPLASH_COOLDOWN := 1.0
## How strongly the water slows down things inside it (stops them bouncing out of the pot).
const WATER_DRAG := 4.0

## 0 = empty (water hidden), 1 = full.
@export_range(0.0, 1.0, 0.01) var water_level: float = 1.0: set = set_water_level
## Set to true when the pot is on a hot stove.
@export var heated: bool = true: set = set_heated
## Play a splash when something is put in. Turn off for the steamer.
@export var play_splash: bool = true
## Looping sound to play while boiling when the model has no boil_sound of its own
## (the steamer uses a steam hiss).
@export var steam_sound: AudioStream
## Height of the water surface (in pot space) when the pot is almost empty.
@export var water_empty_y: float = 0.02
## Height of the water surface when the pot is full. Matches the pot model.
@export var water_full_y: float = 0.1

var _water: Node3D
var _steam: GPUParticles3D
var _bubbles: GPUParticles3D
var _boil_sound: AudioStreamPlayer3D
var _zone: Area3D
var _inside: Array[Cookable] = []
var _was_boiling: bool = false
var _last_splash: Dictionary = {}  # cookable -> time of its last splash, in seconds
var _own_snap_zones: Array[XRToolsSnapZone] = []


func _ready() -> void:
	add_to_group(&"cooking_pot")
	_water = find_child("water", true, false) as Node3D
	if _water == null:
		push_warning("CookingPot: no node called 'water' found in the pot model.")
	_steam = find_child("steam", true, false) as GPUParticles3D
	_bubbles = find_child("bubbles", true, false) as GPUParticles3D
	_boil_sound = find_child("boil_sound", true, false) as AudioStreamPlayer3D
	if _boil_sound == null and steam_sound != null:
		_boil_sound = AudioStreamPlayer3D.new()
		_boil_sound.stream = steam_sound
		_boil_sound.bus = &"SFX"
		_boil_sound.unit_size = 2.0
		_boil_sound.finished.connect(_on_boil_sound_finished)  # in case the file does not loop
		add_child(_boil_sound)
	_zone = get_node_or_null("CookZone") as Area3D
	if _zone != null:
		_zone.body_entered.connect(_on_zone_entered)
		_zone.body_exited.connect(_on_zone_exited)
		_zone.area_entered.connect(_on_zone_entered)
		_zone.area_exited.connect(_on_zone_exited)
	# Things clicked into a snap zone of this pot (the siomai in the steamer) leave the cook
	# zone because held objects change layer, but they are still in the pot and keep cooking.
	var owner_node := get_parent()
	if owner_node != null:
		for node in owner_node.find_children("*", "XRToolsSnapZone", true, false):
			var zone := node as XRToolsSnapZone
			_own_snap_zones.append(zone)
			zone.has_picked_up.connect(_on_own_zone_picked_up)
	_apply_water()
	# Set the effects once now, so a pot that starts cold does not keep the scene's
	# default steam running.
	_was_boiling = is_boiling()
	_set_boil_effects(_was_boiling)
	_refresh()


func is_boiling() -> bool:
	return heated and water_level > 0.0


func fill() -> void:
	set_water_level(1.0)


func empty() -> void:
	set_water_level(0.0)


func set_water_level(value: float) -> void:
	water_level = clampf(value, 0.0, 1.0)
	_apply_water()
	water_level_changed.emit(water_level)
	_refresh()


func set_heated(value: bool) -> void:
	heated = value
	_refresh()


## Puts a Cookable in the pot. The CookZone calls this by itself; call it directly
## if you place dumplings in the pot without physics.
func add_cookable(cookable: Cookable) -> void:
	if cookable != null and not _inside.has(cookable):
		_inside.append(cookable)
		_set_water_drag(cookable, true)
		if play_splash and water_level > 0.0 and _may_splash(cookable):
			Sfx.play_at(get_tree(), Sfx.SPLASH, cookable.global_position)
	_refresh()


## Takes a Cookable out of the pot and stops it cooking.
func remove_cookable(cookable: Cookable) -> void:
	if cookable == null:
		return
	_inside.erase(cookable)
	if is_instance_valid(cookable):
		cookable.stop_cooking()
		_set_water_drag(cookable, false)
	_refresh()


func get_cookables() -> Array[Cookable]:
	return _inside.duplicate()


func _apply_water() -> void:
	if _water == null:
		return
	_water.visible = water_level > 0.0
	_water.position.y = lerpf(water_empty_y, water_full_y, water_level)
	if _steam != null:
		_steam.position.y = _water.position.y
	if _bubbles != null:
		_bubbles.position.y = _water.position.y + BUBBLES_ABOVE_WATER


## Starts or stops cooking for everything inside, and announces boiling changes.
func _refresh() -> void:
	var boiling := is_boiling()
	for cookable in _inside.duplicate():
		if not is_instance_valid(cookable):
			_inside.erase(cookable)
			continue
		cookable.set_cooking(boiling)
	if boiling != _was_boiling:
		_was_boiling = boiling
		_set_boil_effects(boiling)
		boiling_changed.emit(boiling)


func _set_boil_effects(boiling: bool) -> void:
	if _steam != null:
		_steam.emitting = boiling
	if _bubbles != null:
		_bubbles.emitting = boiling
	if _boil_sound != null:
		if boiling and not _boil_sound.playing:
			_boil_sound.play()
		elif not boiling:
			_boil_sound.stop()


func _on_zone_entered(node: Node3D) -> void:
	for cookable in _cookables_in(node):
		add_cookable(cookable)


func _on_zone_exited(node: Node3D) -> void:
	for zone in _own_snap_zones:
		if zone.picked_up_object == node:
			return  # clicked into this pot, not taken out
	for cookable in _cookables_in(node):
		remove_cookable(cookable)


func _on_own_zone_picked_up(what: Node3D) -> void:
	for cookable in _cookables_in(what):
		add_cookable(cookable)


## Cookables that are the given node or live somewhere below it (for example inside
## a pickable that entered the zone).
func _cookables_in(node: Node) -> Array[Cookable]:
	var found: Array[Cookable] = []
	for candidate in get_tree().get_nodes_in_group(&"cookable"):
		var cookable := candidate as Cookable
		if cookable != null and (cookable == node or node.is_ancestor_of(cookable)):
			found.append(cookable)
	return found


## True if this cookable has not splashed in the last SPLASH_COOLDOWN seconds.
func _may_splash(cookable: Cookable) -> bool:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_splash.get(cookable, -SPLASH_COOLDOWN)) < SPLASH_COOLDOWN:
		return false
	_last_splash[cookable] = now
	return true


## Makes the dumpling feel the water: it slows down and settles instead of bouncing about.
func _set_water_drag(cookable: Cookable, in_water: bool) -> void:
	var body := cookable.get_parent()
	while body != null and not (body is RigidBody3D):
		body = body.get_parent()
	var rigid := body as RigidBody3D
	if rigid == null:
		return
	if in_water:
		if not rigid.has_meta(&"dry_damp"):
			rigid.set_meta(&"dry_damp", Vector2(rigid.linear_damp, rigid.angular_damp))
		rigid.linear_damp = maxf(rigid.linear_damp, WATER_DRAG)
		rigid.angular_damp = maxf(rigid.angular_damp, WATER_DRAG)
	elif rigid.has_meta(&"dry_damp"):
		var dry: Vector2 = rigid.get_meta(&"dry_damp")
		rigid.linear_damp = dry.x
		rigid.angular_damp = dry.y
		rigid.remove_meta(&"dry_damp")


func _on_boil_sound_finished() -> void:
	if is_boiling() and _boil_sound != null:
		_boil_sound.play()
