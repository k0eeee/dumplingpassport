@tool
extends PanelContainer

@export var country: String = "POLSKA":
	set(value):
		country = value
		_update()
@export var dish: String = "Pierogi":
	set(value):
		dish = value
		_update()
@export var stamp_color: Color = Color("D93B57"):
	set(value):
		stamp_color = value
		_update()
@export var stamped: bool = false:
	set(value):
		stamped = value
		_update()

const NOT_EARNED_COLOR := Color("C9B7BD")

func _ready() -> void:
	_update()

func _update() -> void:
	if not is_node_ready():
		return
	$VBox/Country.text = country
	$VBox/Dish.text = dish
	var col := stamp_color if stamped else NOT_EARNED_COLOR
	var box := (get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	box.border_color = col
	add_theme_stylebox_override("panel", box)
	$VBox/Country.add_theme_color_override("font_color", col)
	$VBox/Dish.add_theme_color_override("font_color", col)
	$VBox/Heart.modulate = col
	modulate.a = 1.0 if stamped else 0.6

# Call this from game code when the dish is finished: the stamp thumps down.
func stamp() -> void:
	stamped = true
	$StampSound.play()
	pivot_offset = size / 2
	scale = Vector2(1.6, 1.6)
	rotation = deg_to_rad(-14)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", deg_to_rad(-6), 0.25)
