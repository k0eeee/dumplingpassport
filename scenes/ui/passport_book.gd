extends PanelContainer
## Interactive 2D passport: a cover, a stamps page (with stars and Visit buttons)
## and a culture cards page. It reads the stamps and stars from the PassportData
## autoload and refreshes itself whenever the passport changes.
##
## For game code:
##   visit_requested(recipe_id)  – a Visit button was pressed (load that kitchen);
##                                 "final_table" once all three stamps are collected
##   hints_toggled(enabled)      – the Hints switch changed (challenge mode = off)
##   opened                      – the cover was opened
##   show_page(0 / 1 / 2)        – 0 = cover, 1 = stamps, 2 = culture cards

signal visit_requested(recipe_id: StringName)
signal hints_toggled(enabled: bool)
signal opened

const STAR_FILLED := preload("res://assets/ui/icons/star_filled.png")
const STAR_EMPTY := preload("res://assets/ui/icons/star_empty.png")
const LOCKED_COLOR := Color("C9B7BD")
const LAST_PAGE := 2

## Recipe id for each country, in order: Poland, Lithuania, Philippines.
@export var recipe_ids: Array[StringName] = [&"pierogi_ruskie", &"cepelinai", &"siomai"]
## Dish names, used on locked culture cards ("Cook Pierogi to unlock this card!").
@export var dish_names: Array[String] = ["Pierogi", "Cepelinai", "Siomai"]
## Each country's stamp colour, used on unlocked culture cards.
@export var country_colors: Array[Color] = [Color("D93B57"), Color("C98A12"), Color("3B82C4")]
## Id sent with visit_requested by the final table button (shown once every stamp is earned).
@export var final_table_id: StringName = &"final_table"

@onready var _cover: Control = $VBox/Cover
@onready var _stamps_page: Control = $VBox/StampsPage
@onready var _culture_page: Control = $VBox/CulturePage
@onready var _nav: Control = $VBox/Nav
@onready var _page_label: Label = $VBox/Nav/PageLabel
@onready var _back_button: Button = $VBox/Nav/BackButton
@onready var _next_button: Button = $VBox/Nav/NextButton
@onready var _hints_toggle: CheckButton = $VBox/Nav/HintsToggle
@onready var _star_rows: HBoxContainer = $VBox/StampsPage/StarRows
@onready var _click: AudioStreamPlayer = $ClickSound
@onready var _visit_buttons: Array = [
	$VBox/StampsPage/VisitRow/VisitPoland,
	$VBox/StampsPage/VisitRow/VisitLithuania,
	$VBox/StampsPage/VisitRow/VisitPhilippines,
]
@onready var _cards: Array = [
	$VBox/CulturePage/Cards/CardPoland,
	$VBox/CulturePage/Cards/CardLithuania,
	$VBox/CulturePage/Cards/CardPhilippines,
]

var _page: int = 0
var _card_texts: Array[String] = []
var _celebrated: bool = false


func _ready() -> void:
	for card in _cards:
		var body := (card as Node).get_node("VBox/Body") as Label
		_card_texts.append(body.text)
	_build_star_rows()

	($VBox/Cover/CoverVBox/OpenButton as Button).pressed.connect(_on_open_pressed)
	_back_button.pressed.connect(_on_back_pressed)
	_next_button.pressed.connect(_on_next_pressed)
	_hints_toggle.toggled.connect(_on_hints_toggled)
	for i in _visit_buttons.size():
		(_visit_buttons[i] as Button).pressed.connect(_on_visit_pressed.bind(i))
	var final_button := _final_table_button()
	if final_button != null:
		final_button.pressed.connect(_on_final_table_pressed)

	var passport := _passport_data()
	if passport != null:
		passport.connect("passport_changed", refresh)
	refresh()
	show_page(0)


## 0 = cover, 1 = stamps, 2 = culture cards.
func show_page(index: int) -> void:
	_page = clampi(index, 0, LAST_PAGE)
	_cover.visible = _page == 0
	_stamps_page.visible = _page == 1
	_culture_page.visible = _page == 2
	_nav.visible = _page > 0
	_page_label.text = "Page %d of %d" % [_page, LAST_PAGE]
	_next_button.disabled = _page == LAST_PAGE


## Updates the stars and culture cards from PassportData.
func refresh() -> void:
	var passport := _passport_data()
	for i in recipe_ids.size():
		var stars: int = 0
		if passport != null:
			stars = passport.call("get_stars", recipe_ids[i])
		_set_stars(i, stars)
		_set_card_unlocked(i, stars > 0)
	_update_banner(passport)


## Shows the "all stamps" banner once every country has a stamp, with a little pop
## the first time it appears.
func _update_banner(passport: Node) -> void:
	var banner := get_node_or_null("VBox/StampsPage/AllStampsBanner") as Control
	if banner == null:
		return
	var count: int = 0
	if passport != null:
		count = passport.call("stamp_count")
	var all_stamps := count >= recipe_ids.size()
	banner.visible = all_stamps
	var final_button := _final_table_button()
	if final_button != null:
		final_button.visible = all_stamps
	if all_stamps and not _celebrated and is_inside_tree():
		_celebrated = true
		banner.pivot_offset = banner.size / 2
		banner.scale = Vector2(0.6, 0.6)
		create_tween().tween_property(banner, "scale", Vector2.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _build_star_rows() -> void:
	for i in recipe_ids.size():
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(220, 40)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 4)
		for s in 3:
			var star := TextureRect.new()
			star.texture = STAR_EMPTY
			star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star.custom_minimum_size = Vector2(40, 40)
			row.add_child(star)
		_star_rows.add_child(row)


func _set_stars(index: int, stars: int) -> void:
	if index >= _star_rows.get_child_count():
		return
	var row := _star_rows.get_child(index)
	for s in 3:
		var star := row.get_child(s) as TextureRect
		star.texture = STAR_FILLED if s < stars else STAR_EMPTY


func _set_card_unlocked(index: int, unlocked: bool) -> void:
	if index >= _cards.size():
		return
	var card := _cards[index] as PanelContainer
	var color: Color = country_colors[index] if unlocked else LOCKED_COLOR

	var box := card.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	if box != null:
		box.border_color = color
		card.add_theme_stylebox_override("panel", box)

	var title := card.get_node("VBox/Title") as Label
	title.add_theme_color_override("font_color", color)
	var body := card.get_node("VBox/Body") as Label
	body.text = _card_texts[index] if unlocked else "Cook %s to unlock this card!" % dish_names[index]
	(card.get_node("VBox/Word") as Label).visible = unlocked
	card.modulate.a = 1.0 if unlocked else 0.6


func _on_open_pressed() -> void:
	_play_click()
	show_page(1)
	opened.emit()


func _on_back_pressed() -> void:
	_play_click()
	show_page(_page - 1)


func _on_next_pressed() -> void:
	_play_click()
	show_page(_page + 1)


func _on_visit_pressed(index: int) -> void:
	_play_click()
	visit_requested.emit(recipe_ids[index])


func _on_final_table_pressed() -> void:
	_play_click()
	visit_requested.emit(final_table_id)


func _final_table_button() -> Button:
	return get_node_or_null("VBox/StampsPage/FinalTableButton") as Button


func _on_hints_toggled(enabled: bool) -> void:
	_play_click()
	hints_toggled.emit(enabled)


func _play_click() -> void:
	if _click != null and _click.stream != null:
		_click.play()


func _passport_data() -> Node:
	return get_node_or_null("/root/PassportData")
