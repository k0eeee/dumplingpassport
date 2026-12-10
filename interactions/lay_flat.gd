class_name LayFlat
extends Node
## Add as a child of a pickable (e.g. the pierogi DoughBall). Every time the player lets
## go of it, it turns upright: it keeps the way it was facing but loses any tilt, so the
## dough always lies flat on the board.

## How long the little turn takes, in seconds. 0 = snap straight away.
@export var turn_seconds: float = 0.15

var _tween: Tween


func _ready() -> void:
	var body := get_parent()
	if body == null or not body.has_signal("dropped"):
		push_warning("LayFlat: put me directly under a pickable.")
		return
	body.connect("dropped", _on_dropped)


func _on_dropped(_pickable: Node) -> void:
	var body := get_parent() as Node3D
	if body == null:
		return
	if body is RigidBody3D:
		(body as RigidBody3D).angular_velocity = Vector3.ZERO

	# Which way it faces, flattened onto the table.
	var forward := body.global_basis.z
	forward.y = 0.0
	if forward.length() < 0.01:
		forward = body.global_basis.x
		forward.y = 0.0
	var yaw := atan2(forward.x, forward.z) if forward.length() >= 0.01 else 0.0

	var scale := body.global_basis.get_scale()
	var from := body.global_basis.get_rotation_quaternion()
	var to := Quaternion(Vector3.UP, yaw)
	if turn_seconds <= 0.0:
		body.global_basis = Basis(to).scaled(scale)
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(
		func(t: float) -> void: body.global_basis = Basis(from.slerp(to, t)).scaled(scale),
		0.0, 1.0, turn_seconds
	)
