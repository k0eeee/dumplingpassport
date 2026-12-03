@tool
extends HBoxContainer

const FILLED := preload("res://assets/ui/icons/star_filled.png")
const EMPTY := preload("res://assets/ui/icons/star_empty.png")

@export_range(0, 3) var stars: int = 0:
	set(value):
		stars = value
		_update()

func _ready() -> void:
	_update()

func _update() -> void:
	if not is_node_ready():
		return
	for i in 3:
		var star := get_child(i) as TextureRect
		star.texture = FILLED if i < stars else EMPTY

# Call this from game code: stars pop in one by one.
func show_stars(count: int) -> void:
	stars = 0
	for i in count:
		await get_tree().create_timer(0.3).timeout
		var star := get_child(i) as TextureRect
		star.texture = FILLED
		$StarSound.play()
		star.pivot_offset = star.size / 2
		star.scale = Vector2(1.5, 1.5)
		create_tween().tween_property(star, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	stars = count
