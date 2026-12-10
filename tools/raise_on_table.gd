@tool
extends EditorScript
## Run ONCE per kitchen: open the kitchen scene, open this script in the Script tab,
## then File > Run (Ctrl + Shift + X). Everything sitting on the table top is lifted
## 0.5 cm so it stops clipping into the table and tablecloth. Then save the scene.
## Running it twice lifts things twice, so check the Output list it prints.

const RAISE := 0.005
const TABLE_TOP_MIN := 0.74
const TABLE_TOP_MAX := 0.82
const SKIP := ["table", "tablecloth", "XROrigin3D", "GameSystems", "WorldEnvironment",
	"DirectionalLight3D", "OpenXRFbSceneManager"]


func _run() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root == null:
		print("[raise] Open a kitchen scene first.")
		return
	var moved := 0
	for child in root.get_children():
		if not (child is Node3D) or String(child.name) in SKIP:
			continue
		var node := child as Node3D
		var y := node.position.y
		if y >= TABLE_TOP_MIN and y <= TABLE_TOP_MAX:
			node.position.y = y + RAISE
			print("[raise] %s  %.3f -> %.3f" % [node.name, y, node.position.y])
			moved += 1
	print("[raise] Lifted %d things in %s. Now press Ctrl + S." % [moved, root.name])
