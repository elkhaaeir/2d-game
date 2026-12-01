extends Control

signal confirmed

func _on_yes_pressed() -> void:
	confirmed.emit()
