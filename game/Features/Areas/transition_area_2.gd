extends "res://Features/Areas/portal_marker.gd"

const NEXT_SCENE: String = "res://Features/Areas/area_2.tscn"
var transition_started := false

func _on_body_entered(body: Node2D) -> void:
	if transition_started or body.name != "Player":
		return

	if not GameManager.spoke_to_villager:
		show_objective_blocked(body)
		return

	if not GameManager.has_key:
		print("Kamu membutuhkan Key Item untuk melanjutkan!")
		return

	if not ResourceLoader.exists(NEXT_SCENE):
		push_error("Scene tujuan tidak ditemukan: " + NEXT_SCENE)
		return

	transition_started = true
	ProgressManager.unlock_chapter(2)
	get_tree().call_deferred("change_scene_to_file", NEXT_SCENE)
