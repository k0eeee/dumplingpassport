extends XRController3D
## Lets a Touch controller act like a tracked hand for the touch steps.
##
## The touch triggers (kneading, sealing, shaping, pleating) ask whatever touched them for its
## current "gesture", the way the hand script does ("Fist" or "Index Pinch"). A tracked hand
## makes those with its fingers. A controller makes them with its buttons:
##   grip button    -> "Fist"
##   trigger button -> "Index Pinch"

const FIST := "Fist"
const PINCH := "Index Pinch"

## The pose being made right now ("" if none). Read by StepTouchTrigger.
var gesture: String = ""


func _process(_delta: float) -> void:
	if is_button_pressed(&"grip_click"):
		gesture = FIST
	elif is_button_pressed(&"trigger_click"):
		gesture = PINCH
	else:
		gesture = ""
