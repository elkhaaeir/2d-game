extends CanvasLayer

const PIXEL_FONT = preload("res://Assets-menu/Font/Black Pixel.ttf")
const HEART = preload("res://Assets-gameplay/Sprites-gameplay/heart_32x32.png")
const OXYGEN = preload("res://Assets-gameplay/Sprites-gameplay/icon_oxygen.png")
var hp_bar: ProgressBar
var oxygen_bar: ProgressBar
var oxygen_label: Label
var hotbar_slots: Array[Button] = []

func _ready() -> void:
	$MarginContainer.hide()
	_build_status()
	_build_hotbar()
	update_hud()

func _frame(fill: Color, border: Color, width := 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func _build_status() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.add_theme_stylebox_override("panel", _frame(Color(0.07, 0.07, 0.08, 0.88), Color(0.52, 0.42, 0.28), 3))
	add_child(panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 5)
	panel.add_child(rows)
	hp_bar = _status_row(rows, HEART, Color(0.75, 0.19, 0.17), false)
	oxygen_bar = _status_row(rows, OXYGEN, Color(0.24, 0.61, 0.78), true)

func _status_row(parent: VBoxContainer, icon: Texture2D, fill: Color, show_time: bool) -> ProgressBar:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	parent.add_child(row)
	var image := TextureRect.new()
	image.texture = icon
	image.custom_minimum_size = Vector2(28, 28)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(image)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(180, 20)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _frame(Color(0.12, 0.1, 0.11), Color(0.025, 0.025, 0.03), 2))
	bar.add_theme_stylebox_override("fill", _frame(fill, fill.darkened(0.3), 2))
	row.add_child(bar)
	if show_time:
		oxygen_label = Label.new()
		oxygen_label.custom_minimum_size = Vector2(60, 0)
		oxygen_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		oxygen_label.add_theme_font_override("font", PIXEL_FONT)
		oxygen_label.add_theme_font_size_override("font_size", 18)
		oxygen_label.add_theme_color_override("font_color", Color(0.8, 0.92, 0.94))
		row.add_child(oxygen_label)
	return bar

func _build_hotbar() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -190
	panel.offset_right = 190
	panel.offset_top = -110
	panel.offset_bottom = -38
	panel.add_theme_stylebox_override("panel", _frame(Color(0.07, 0.06, 0.07, 0.93), Color(0.52, 0.42, 0.28), 3))
	add_child(panel)
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 5)
	panel.add_child(slots)
	var methods := ["use_medkit", "use_oxygen", "use_weapon"]
	for index in range(3):
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(116, 54)
		button.add_theme_font_override("font", PIXEL_FONT)
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", Color(0.94, 0.88, 0.72))
		button.add_theme_stylebox_override("normal", _frame(Color(0.16, 0.13, 0.12), Color(0.34, 0.28, 0.22), 2))
		button.add_theme_stylebox_override("hover", _frame(Color(0.29, 0.23, 0.16), Color(0.85, 0.66, 0.36), 2))
		button.add_theme_stylebox_override("pressed", _frame(Color(0.35, 0.24, 0.13), Color(1.0, 0.78, 0.4), 2))
		button.pressed.connect(Callable(InventoryArea, methods[index]))
		slots.add_child(button)
		hotbar_slots.append(button)

func update_hud() -> void:
	if not is_instance_valid(hp_bar):
		return
	hp_bar.max_value = GameManager.player_max_hp
	hp_bar.value = GameManager.player_hp
	oxygen_bar.max_value = GameManager.oxygen_max
	oxygen_bar.value = GameManager.oxygen
	oxygen_label.text = "%02d:%02d" % [int(GameManager.oxygen / 60), int(GameManager.oxygen) % 60]
	if hotbar_slots.size() == 3:
		hotbar_slots[0].text = "1 MEDKIT\nx%d" % GameManager.medkit_count
		hotbar_slots[1].text = "2 OKSIGEN\nx%d" % GameManager.oxygen_count
		hotbar_slots[2].text = "3 SENJATA\nx%d" % GameManager.senjata_count

func show_hud() -> void:
	show()

func hide_hud() -> void:
	hide()
