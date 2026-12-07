class_name Sfx
extends RefCounted
## One-shot sound effects that play from a spot in the room, so the player hears where
## they happened. Nothing to set up:
##
##   Sfx.play_at(get_tree(), Sfx.SPLASH, global_position)
##
## The sound plays from a temporary AudioStreamPlayer3D that removes itself when done.
## The passport book, the stamp and the star score play their own sounds from their
## scenes, and the pot has its own boil loop, so those are not here.

const SPARKLE := preload("res://assets/audio/sparkle.wav")
const BURST := preload("res://assets/audio/burst.wav")
const SPLASH := preload("res://assets/audio/splash.wav")
const KNEAD := preload("res://assets/audio/knead.wav")
const ROLL := preload("res://assets/audio/roll.wav")
const CUT := preload("res://assets/audio/cut.wav")
const PINCH := preload("res://assets/audio/pinch.wav")


## Plays a sound at a world position. Returns the player, or null if nothing played.
static func play_at(
	tree: SceneTree, stream: AudioStream, world_position: Vector3, volume_db: float = 0.0
) -> AudioStreamPlayer3D:
	if tree == null or stream == null or tree.current_scene == null:
		return null
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.volume_db = volume_db
	tree.current_scene.add_child(player)
	player.global_position = world_position
	player.finished.connect(player.queue_free)
	player.play()
	return player


## The sound that fits what the player does in a recipe step, or null if there is none.
static func for_step(step_id: StringName) -> AudioStream:
	match step_id:
		&"make_dough":
			return KNEAD
		&"roll_dough":
			return ROLL
		&"cut_circles":
			return CUT
		&"fold_seal", &"pleat":
			return PINCH
	return null
