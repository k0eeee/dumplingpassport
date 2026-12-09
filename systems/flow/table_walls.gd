class_name TableWalls
extends Node
## Invisible low walls around the table so things can't be knocked or dropped off the edge.
##
## It finds the node called "table" in the kitchen and builds four walls just outside its edges
## (a little gap is left so things that hang over the edge a bit still fit). The walls are
## solid for things lying on the table but never get in the way of hands, because hands do not
## collide with them. Add it once per kitchen (it lives in GameSystems).

## Name of the table node in the kitchen scene.
@export var table_name: String = "table"
## Size of the tabletop, in metres (x = width, y = depth).
@export var table_size: Vector2 = Vector2(1.4, 0.8)
## Height of the tabletop above the floor, in metres.
@export var table_top: float = 0.75
## How high the walls reach above the tabletop, in metres.
@export var wall_height: float = 0.6
## How thick each wall is, in metres.
@export var wall_thickness: float = 0.1
## Gap between the table edge and the wall, in metres. Keep at 0 so nothing slips past.
@export var edge_gap: float = 0.0
## Show the walls as a faint glass, to see where they are while testing. Turn off when happy.
@export var show_walls: bool = true
## Fallback middle of the table if no node called "table" is found (x and z).
@export var fallback_centre: Vector2 = Vector2(0.0, -0.6)


func _ready() -> void:
	_build.call_deferred()


func _build() -> void:
	var centre := fallback_centre
	var scene := get_tree().current_scene
	var table := scene.find_child(table_name, false, false) as Node3D if scene != null else null
	if table != null:
		centre = Vector2(table.global_position.x, table.global_position.z)

	var body := StaticBody3D.new()
	body.name = "TableWallBody"
	add_child(body)

	var half_x := table_size.x / 2.0 + edge_gap + wall_thickness / 2.0
	var half_z := table_size.y / 2.0 + edge_gap + wall_thickness / 2.0
	var length_x := table_size.x + 2.0 * (edge_gap + wall_thickness)
	var length_z := table_size.y + 2.0 * (edge_gap + wall_thickness)
	var y := table_top + wall_height / 2.0

	# Left and right walls, then the back and front walls.
	for side in [-1.0, 1.0]:
		_add_wall(body, Vector3(wall_thickness, wall_height, length_z),
			Vector3(centre.x + side * half_x, y, centre.y))
		_add_wall(body, Vector3(length_x, wall_height, wall_thickness),
			Vector3(centre.x, y, centre.y + side * half_z))
	print("[walls] built around the table at %s" % centre)


func _add_wall(body: StaticBody3D, size: Vector3, position: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = position
	body.add_child(shape)
	if show_walls:
		var mesh := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		box_mesh.size = size
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.5, 0.8, 1.0, 0.18)
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		box_mesh.material = glass
		mesh.mesh = box_mesh
		mesh.position = position
		body.add_child(mesh)
