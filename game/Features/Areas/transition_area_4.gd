extends "res://Features/Areas/portal_marker.gd"

const NEXT_SCENE := "res://Features/Story/arc_1_outro.tscn"
var transition_started := false

func _on_body_entered(body: Node2D) -> void:
	if transition_started or body.name != "Player": return
	if not GameManager.defeated_enemies.has("enemy_1"):
		show_objective_blocked(body)
		return
	if not ResourceLoader.exists(NEXT_SCENE):
		push_error("Scene tujuan tidak ditemukan: " + NEXT_SCENE)
		return
	transition_started = true
	ProgressManager.unlock_chapter(3)
	get_tree().call_deferred("change_scene_to_file", NEXT_SCENE)
