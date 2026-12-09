extends PanelContainer
## A small settings panel for the table: Height moves the table up and down, Distance moves the
## player closer to or further from it. The values are saved by GameFlow, so they stick between
## runs. It is shown beside the passport book and in every kitchen.

## How much one press of a height button moves the table, in metres.
const HEIGHT_STEP := 0.02
## How much one press of a distance button moves the player, in metres.
const DISTANCE_STEP := 0.05

@onready var _height_value: Label = $VBox/HeightRow/Value
@onready var _distance_value: Label = $VBox/DistanceRow/Value


func _ready() -> void:
	$VBox/HeightRow/Down.pressed.connect(func() -> void: GameFlow.nudge_table_height(-HEIGHT_STEP))
	$VBox/HeightRow/Up.pressed.connect(func() -> void: GameFlow.nudge_table_height(HEIGHT_STEP))
	$VBox/DistanceRow/Down.pressed.connect(
		func() -> void: GameFlow.nudge_stand_distance(-DISTANCE_STEP))
	$VBox/DistanceRow/Up.pressed.connect(
		func() -> void: GameFlow.nudge_stand_distance(DISTANCE_STEP))
	$VBox/Reset.pressed.connect(GameFlow.reset_calibration)
	_setup_put_back_button.call_deferred()
	GameFlow.calibration_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_height_value.text = "%+d cm" % roundi(GameFlow.table_raise * 100.0)
	_distance_value.text = "%d cm" % roundi(GameFlow.stand_distance * 100.0)


## The "Put items back" button only appears where there are items to put back (the kitchens).
func _setup_put_back_button() -> void:
	var button: Button = $VBox/PutBack
	var resetter := get_tree().get_first_node_in_group(ItemResetter.GROUP) as ItemResetter
	button.visible = resetter != null
	if resetter != null:
		button.pressed.connect(resetter.reset_items)
