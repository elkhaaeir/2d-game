extends CharacterBody2D
class_name PlayerController

@export var speed = 10.0
@export var jump_power = 10.0
@onready var interaction_area: Area2D = $Direction/InteractionArea
@onready var footsteps: AudioStreamPlayer = $Footsteps

var speed_multiplier = 30.0
var jump_multiplier = -30.0
var direction = 0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var oxygen_timer = 0.0
var footstep_timer := 0.0

const DIALOGUE_RESOURCE: DialogueResource = preload("res://Features/Interactions/dialogue/dialogue1.dialogue")
const UI_FONT = preload("res://Assets-menu/Font/Black Pixel.ttf")
var dialogue_balloon: CanvasLayer = null
var nearby_npc: Node = null
var interaction_hint: Label
var objective_label: Label
var objective_notice: Label
var notice_timer := 0.0
var oxygen_warning: Label
var dialogue_active := false


func _ready():
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	if not GameManager.returning_from_battle and get_parent().get_node_or_null("RespawnPoint") == null:
		GameManager.set_respawn_point(global_position)

	if GameManager.returning_from_battle:

		# Menunggu Area selesai mengatur Respawn Point
		await get_tree().process_frame

		if GameManager.player_game_over:

			# Kembali ke Respawn Point
			global_position = GameManager.respawn_position

			# Memulihkan HP dan Oxygen
			GameManager.player_hp = GameManager.player_max_hp
			GameManager.oxygen = GameManager.oxygen_max

			# Mengatur ulang status Game Over
			GameManager.player_game_over = false
			GameManager.game_over_reason = ""

		else:

			# Kembali ke posisi sebelum Battle
			global_position = GameManager.player_position

		GameManager.returning_from_battle = false

	# Mengatur ulang timer Oxygen
	oxygen_timer = 0.0

	PlayerHUD.show_hud()
	PlayerHUD.update_hud()
	_create_horror_atmosphere()
	_create_interaction_hint()
	_create_controls_hint()
	_create_objective_ui()
	_create_oxygen_warning()
	for drop in GameManager.loot_drops:
		if drop.scene == get_tree().current_scene.scene_file_path:
			var pickup = load("res://Features/Items/medkit_pickup.tscn" if drop.type == "medkit" else "res://Features/Items/item_pickup.tscn").instantiate()
			pickup.item_type = drop.type
			pickup.loot_id = drop.id
			get_tree().current_scene.add_child.call_deferred(pickup)
			pickup.position = drop.position
			if drop.type == "weapon":
				pickup.get_node("Icon").texture = load("res://Assets-Battle/Sprites-battle/icon_attack.png")


func _unhandled_input(_event: InputEvent):
	if dialogue_active:
		return
	if Input.is_action_just_pressed("dialogue"):

		var interactions = interaction_area.get_overlapping_areas()

		for interaction in interactions:
			if interaction.has_method("action"):
				interaction.action()
				return

func _input(event: InputEvent) -> void:
	if dialogue_active:
		return
	if event.is_action_pressed("jump") and is_on_floor():
		velocity.y = jump_power * jump_multiplier

	# Disable the one-way platform collision only while the down key is held.
	if event.is_action_pressed("move_down"):
		set_collision_mask_value(10, false)
	elif event.is_action_released("move_down"):
		set_collision_mask_value(10, true)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	direction = 0 if dialogue_active else Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * speed * speed_multiplier
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * speed_multiplier)

	move_and_slide()
	_update_interaction_hint()
	_update_footsteps(delta)

func _on_dialogue_started(_resource: DialogueResource) -> void:
	dialogue_active = true
	velocity.x = 0
	set_collision_mask_value(10, true)

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	dialogue_active = false

func _process(delta):
	_update_oxygen_warning()
	if notice_timer > 0.0:
		notice_timer -= delta
		if notice_timer <= 0.0 and is_instance_valid(objective_notice):
			objective_notice.hide()
	oxygen_timer += delta

	while oxygen_timer >= 1.0:
		oxygen_timer -= 1.0

		if GameManager.oxygen > 0:
			GameManager.oxygen -= 1
			PlayerHUD.update_hud()
			
			if InventoryArea.visible:
				InventoryArea.update_inventory()

		elif GameManager.oxygen <= 0:
			GameManager.oxygen = 0
			GameManager.player_hp = maxi(0, GameManager.player_hp - 5)
			PlayerHUD.update_hud()
			if GameManager.player_hp > 0:
				continue
			GameManager.player_game_over = true
			GameManager.game_over_reason = "oxygen"

			# Menyimpan scene Area saat ini
			GameManager.current_level_path = get_tree().current_scene.scene_file_path

			# Berpindah ke tampilan Game Over
			get_tree().change_scene_to_file("res://Features/Battle/battle_scene.tscn")
			return

func _create_interaction_hint() -> void:
	interaction_hint = Label.new()
	interaction_hint.text = "[ENTER] Interaksi / Bicara"
	interaction_hint.add_theme_font_override("font", UI_FONT)
	interaction_hint.add_theme_font_size_override("font_size", 22)
	interaction_hint.add_theme_color_override("font_color", Color(1, 0.9, 0.45))
	interaction_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	interaction_hint.add_theme_constant_override("outline_size", 3)
	interaction_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interaction_hint.visible = false
	var ui := CanvasLayer.new()
	ui.layer = 20
	ui.add_child(interaction_hint)
	add_child(ui)

func _create_objective_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 21
	objective_label = Label.new()
	objective_label.add_theme_font_override("font", UI_FONT)
	objective_label.position = Vector2(24, 155)
	objective_label.add_theme_font_size_override("font_size", 18)
	objective_label.add_theme_color_override("font_outline_color", Color.BLACK)
	objective_label.add_theme_constant_override("outline_size", 4)
	ui.add_child(objective_label)
	objective_notice = Label.new()
	objective_notice.add_theme_font_override("font", UI_FONT)
	objective_notice.position = Vector2(24, 185)
	objective_notice.add_theme_font_size_override("font_size", 18)
	objective_notice.add_theme_color_override("font_color", Color(1, 0.8, 0.3))
	objective_notice.add_theme_color_override("font_outline_color", Color.BLACK)
	objective_notice.add_theme_constant_override("outline_size", 4)
	objective_notice.hide()
	ui.add_child(objective_notice)
	add_child(ui)
	GameManager.objective_changed.connect(_refresh_objective)
	_refresh_objective()

func _refresh_objective() -> void:
	objective_label.text = GameManager.objective_text(get_tree().current_scene.scene_file_path)

func show_objective_notice(text: String) -> void:
	if is_instance_valid(objective_notice):
		objective_notice.text = text
		objective_notice.show()
		notice_timer = 3.0

func _create_controls_hint() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 19
	var hint := Label.new()
	hint.add_theme_font_override("font", UI_FONT)
	hint.text = "Gerak: %s / %s  |  Lompat: %s  |  Interaksi: %s  |  Jeda: %s" % [_key_hint("move_left"), _key_hint("move_right"), _key_hint("jump"), _key_hint("dialogue"), _key_hint("game_settings")]
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_left = 12
	hint.offset_right = -12
	hint.offset_top = -58
	hint.offset_bottom = -4
	hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color.WHITE)
	hint.add_theme_color_override("font_outline_color", Color.BLACK)
	hint.add_theme_constant_override("outline_size", 3)
	hint.add_theme_color_override("font_shadow_color", Color.BLACK)
	hint.add_theme_constant_override("shadow_offset_x", 2)
	hint.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(hint)
	add_child(ui)

func _key_hint(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return event.as_text().replace(" - Physical", "").trim_suffix(" (Physical)")
	return "?"

func _create_oxygen_warning() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 21
	oxygen_warning = Label.new()
	oxygen_warning.add_theme_font_override("font", UI_FONT)
	oxygen_warning.position = Vector2(24, 212)
	oxygen_warning.text = "OKSIGEN MENIPIS! Gunakan tabung oksigen [2]."
	oxygen_warning.add_theme_font_size_override("font_size", 18)
	oxygen_warning.add_theme_color_override("font_color", Color(1, 0.72, 0.3))
	oxygen_warning.add_theme_color_override("font_outline_color", Color.BLACK)
	oxygen_warning.add_theme_constant_override("outline_size", 4)
	oxygen_warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(oxygen_warning)
	add_child(ui)
	_update_oxygen_warning()

func _update_oxygen_warning() -> void:
	if is_instance_valid(oxygen_warning):
		oxygen_warning.visible = GameManager.oxygen <= 30
		oxygen_warning.text = "OKSIGEN MENIPIS! Gunakan tabung oksigen [2]." if GameManager.oxygen_count > 0 else "OKSIGEN MENIPIS! Cari tabung oksigen."
		if GameManager.oxygen <= 0:
			oxygen_warning.text = "OKSIGEN HABIS! HP berkurang. Gunakan oksigen [2]."

func _create_horror_atmosphere() -> void:
	var scene_path := get_tree().current_scene.scene_file_path
	var danger_level := 0
	if "area_2.tscn" in scene_path:
		danger_level = 1
	elif "area_3.tscn" in scene_path or "area_4.tscn" in scene_path:
		danger_level = 2
	if danger_level == 0:
		return
	var ui := CanvasLayer.new()
	ui.layer = 5
	var fog := ColorRect.new()
	fog.color = Color(0.03, 0.08, 0.07, 0.16 + danger_level * 0.06)
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(fog)
	# Perubahan kabut perlahan memberi suasana tanpa mengganggu input.
	var fog_tween := create_tween().set_loops()
	fog_tween.tween_property(fog, "modulate:a", 0.65, 5.0)
	fog_tween.tween_property(fog, "modulate:a", 1.0, 5.0)
	var warning := Label.new()
	warning.add_theme_font_override("font", UI_FONT)
	warning.text = "SENSOR: %s" % ("GANGGUAN TERDETEKSI" if danger_level == 1 else "BAHAYA TINGGI - JAGA OXYGEN")
	warning.position = Vector2(24, 124)
	warning.add_theme_font_size_override("font_size", 16)
	warning.add_theme_color_override("font_color", Color(1, 0.55, 0.35))
	warning.add_theme_color_override("font_outline_color", Color.BLACK)
	warning.add_theme_constant_override("outline_size", 3)
	ui.add_child(warning)
	add_child(ui)

func _update_interaction_hint() -> void:
	if not is_instance_valid(interaction_hint):
		return
	var interactions := interaction_area.get_overlapping_areas()
	interaction_hint.visible = not interactions.is_empty()
	if interaction_hint.visible:
		var target := interactions[0]
		var screen_position := get_viewport().get_canvas_transform() * (target.global_position + Vector2(0, -30))
		var hint_size := interaction_hint.get_combined_minimum_size()
		interaction_hint.position = screen_position - Vector2(hint_size.x / 2.0, hint_size.y)

func _update_footsteps(delta: float) -> void:
	if is_on_floor() and absf(velocity.x) > 5.0:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			footsteps.play()
			footstep_timer = 0.33
	else:
		footstep_timer = 0.0
