extends Node3D
## The final table: all three dumplings side by side, cooked, each with its mascot and a
## card that compares them (dough, filling, shape and how it's cooked).
##
## Opened from the passport's "Visit the final table" button once all three stamps are
## earned. It lives in scenes/kitchens/, so GameFlow treats it like a kitchen: it stands
## the player at the table, adds the pointer, and Esc goes back to the passport.
##
## Scene setup:
##   Dishes          – Node3D holding the three plates and dumplings (they are shown cooked)
##   CardPoland, CardLithuania, CardPhilippines
##                   – Viewport2Din3D panels showing scenes/ui/culture_card.tscn; the text is
##                     filled in from CARDS below
##   PassportPanel   – Viewport2Din3D showing scenes/ui/passport_button.tscn

## Text for each card: node name -> [title, body, word].
const CARDS := {
	"CardPoland": [
		"Pierogi ruskie – Poland",
		"Dough: flour, egg and water\nFilling: potato, twaróg and onion\nShape: a half-moon, pinched shut\nCooked: boiled",
		"smacznego! = enjoy your meal!",
	],
	"CardLithuania": [
		"Cepelinai – Lithuania",
		"Dough: grated and mashed potato\nFilling: meat\nShape: a zeppelin (that's the name!)\nCooked: simmered, with sour cream and spirgai",
		"skanaus! = enjoy your meal!",
	],
	"CardPhilippines": [
		"Siomai – Philippines",
		"Wrapper: thin wheat wrapper\nFilling: pork, shrimp, carrot, onion and egg\nShape: an open cup, pleated, carrot on top\nCooked: steamed, with toyo and calamansi",
		"kain na! = let's eat!",
	],
}


func _ready() -> void:
	var dishes := get_node_or_null("Dishes")
	if dishes != null:
		for mesh in dishes.find_children("*", "MeshInstance3D", true, false):
			_show_cooked(mesh as MeshInstance3D)

	# Each panel builds its 2D scene in its own _ready, so wait one frame before using them.
	await get_tree().process_frame
	for card_name in CARDS:
		_fill_card(card_name, CARDS[card_name])
	var button := _panel_ui("PassportPanel")
	if button != null:
		button = button.find_child("PassportButton", true, false)
	if button is BaseButton:
		(button as BaseButton).pressed.connect(_on_passport_pressed)


## Sets every cooking material on this mesh to "cooked" (cook_amount 1). Each material is
## copied first, so the dumplings in the kitchens are not changed.
func _show_cooked(mesh: MeshInstance3D) -> void:
	for i in mesh.get_surface_override_material_count():
		var material := mesh.get_surface_override_material(i) as ShaderMaterial
		if material == null:
			continue
		material = material.duplicate() as ShaderMaterial
		material.set_shader_parameter("cook_amount", 1.0)
		mesh.set_surface_override_material(i, material)


## Puts the title, body and word into one culture card panel.
func _fill_card(panel_name: String, texts: Array) -> void:
	var ui := _panel_ui(panel_name)
	if ui == null:
		return
	var labels := ["VBox/Title", "VBox/Body", "VBox/Word"]
	for i in labels.size():
		var label := ui.get_node_or_null(labels[i]) as Label
		if label != null:
			label.text = texts[i]


## The 2D scene shown inside a Viewport2Din3D panel, or null.
func _panel_ui(panel_name: String) -> Node:
	var panel := get_node_or_null(panel_name)
	if panel == null or not panel.has_method("get_scene_instance"):
		return null
	return panel.call("get_scene_instance") as Node


func _on_passport_pressed() -> void:
	GameFlow.go_to_passport()
