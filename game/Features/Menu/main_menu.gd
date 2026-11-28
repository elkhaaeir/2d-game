extends Control

const CHAPTER_SCENES := {
	1: "res://Features/Areas/area_1.tscn", 2: "res://Features/Areas/area_2.tscn",
	3: "res://Features/Areas/area_3.tscn", 4: "res://Features/Areas/area_4.tscn",
}

@onready var main_menu: VBoxContainer = $MainMenu
@onready var options: Panel = $Options
@onready var start_menu: Panel = $StartMenu
@onready var chapter_select: Panel = $ChapterSelect
@onready var continue_button: Button = $StartMenu/VBoxContainer2/VBoxContainer/Continue

func _ready() -> void:
	_show_main_menu()
	_refresh_unlocks()
	PlayerHUD.hide_hud()
	InventoryArea.hide()

func _hide_all_panels() -> void:
	for panel in [main_menu, options, start_menu, chapter_select]:
		panel.visible = false

func _show_main_menu() -> void:
	_hide_all_panels()
	main_menu.visible = true

func _refresh_unlocks() -> void:
	continue_button.disabled = not ProgressManager.has_progress()
	continue_button.tooltip_text = "Buka area berikutnya untuk mengaktifkan Continue." if continue_button.disabled else ""
	for chapter in range(1, 5):
		var button := chapter_select.get_node("VBoxContainer/VBoxContainer2/Chapter%d" % chapter) as Button
		var unlocked := ProgressManager.is_chapter_unlocked(chapter)
		button.disabled = not unlocked
		button.tooltip_text = "" if unlocked else "Selesaikan Chapter %d terlebih dahulu." % (chapter - 1)

func _start_chapter(chapter: int) -> void:
	if not ProgressManager.is_chapter_unlocked(chapter): return
	var scene_path: String = CHAPTER_SCENES.get(chapter, "")
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		push_error("Scene chapter tidak ditemukan: %s" % scene_path)
		return
	get_tree().change_scene_to_file(scene_path)

func _on_start_button_pressed() -> void:
	_hide_all_panels(); start_menu.visible = true
func _on_option_button_pressed() -> void:
	_hide_all_panels(); options.visible = true
func _on_exit_button_pressed() -> void:
	var confirmation := ConfirmationDialog.new()
	confirmation.title = "Exit"
	confirmation.dialog_text = "Are you sure you want to exit?"
	confirmation.ok_button_text = "Yes"
	confirmation.cancel_button_text = "No"
	add_child(confirmation)
	confirmation.confirmed.connect(get_tree().quit)
	confirmation.canceled.connect(confirmation.queue_free)
	confirmation.popup_centered()
func _on_return_button_pressed() -> void: _show_main_menu()
func _on_return_menu_pressed() -> void: _show_main_menu()
func _on_new_game_pressed() -> void:
	if ProgressManager.has_progress():
		var confirmation := ConfirmationDialog.new()
		confirmation.title = "Permainan Baru"
		confirmation.dialog_text = "Mulai dari awal? Progres chapter yang tersimpan akan direset."
		confirmation.ok_button_text = "Mulai Baru"
		confirmation.cancel_button_text = "Batal"
		add_child(confirmation)
		confirmation.confirmed.connect(_start_new_game)
		confirmation.confirmed.connect(confirmation.queue_free)
		confirmation.canceled.connect(confirmation.queue_free)
		confirmation.popup_centered()
		return
	_start_new_game()

func _start_new_game() -> void:
	ProgressManager.reset_progress()
	GameManager.reset_run()
	get_tree().change_scene_to_file("res://Features/Story/arc_1_intro.tscn")
func _on_continue_pressed() -> void:
	if not ProgressManager.has_progress(): return
	_refresh_unlocks(); _hide_all_panels(); chapter_select.visible = true
func _on_chapter_1_pressed() -> void: _start_chapter(1)
func _on_chapter_2_pressed() -> void: _start_chapter(2)
func _on_chapter_3_pressed() -> void: _start_chapter(3)
func _on_chapter_4_pressed() -> void: _start_chapter(4)
func _on_chapter_back_pressed() -> void:
	_hide_all_panels(); start_menu.visible = true
