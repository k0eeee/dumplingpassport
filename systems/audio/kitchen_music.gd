class_name KitchenMusic
extends AudioStreamPlayer
## Plays the background music for the kitchen it is in.
##
## It lives in GameSystems, so every kitchen gets it. The track is chosen from the kitchen's
## file name (for example "lithuania" in lithuania_kitchen.tscn). A kitchen with no track
## listed stays quiet. Add a line to TRACKS when a new track is ready (Poland is still missing).
## It only plays in the real kitchens, because the test scenes have their own music.

const TRACKS := {
	"lithuania": preload("res://assets/audio/music_lithuania.wav"),
	"philippines": preload("res://assets/audio/music_philippines.wav"),
}


func _ready() -> void:
	bus = &"Music"
	finished.connect(play)  # start again if the file does not loop
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/kitchens/"):
		return
	for key in TRACKS:
		if scene.scene_file_path.contains(key):
			stream = TRACKS[key]
			play()
			print("[music] playing the %s track" % key)
			return
	print("[music] no track for %s yet" % scene.scene_file_path)
